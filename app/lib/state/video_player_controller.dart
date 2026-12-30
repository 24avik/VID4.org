import 'dart:async';
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../data/repositories/media_repository.dart';
import '../domain/models/app_models.dart';
import '../domain/models/audio_dsp_settings.dart';
import '../domain/models/video_enhancement.dart';
import 'app_providers.dart';

class ActiveVideoState {
  const ActiveVideoState({
    this.current,
    this.queue = const [],
    this.queueIndex = 0,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.volume = 100.0,
    this.aspectRatio = AspectRatioMode.fit,
    this.isLocked = false,
    this.audioOnlyMode = false,
    this.abStart,
    this.abEnd,
    this.subtitleDelayMs = 0,
    this.sleepTimerRemaining,
    this.tracks = const Tracks(),
    this.activeAudioTrack,
    this.activeSubtitleTrack,
    this.errorMessage,
    this.miniPlayerActive = false,
  });

  final MediaItemView? current;
  final List<MediaItemView> queue;
  final int queueIndex;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final double speed;
  final double volume;
  final AspectRatioMode aspectRatio;
  final bool isLocked;
  final bool audioOnlyMode;
  final Duration? abStart;
  final Duration? abEnd;
  final int subtitleDelayMs;
  final Duration? sleepTimerRemaining;
  final Tracks tracks;
  final AudioTrack? activeAudioTrack;
  final SubtitleTrack? activeSubtitleTrack;
  final String? errorMessage;
  final bool miniPlayerActive;

  bool get hasMedia => current != null;
  bool get isVolumeBoosted => volume > 100.5;

  ActiveVideoState copyWith({
    MediaItemView? current,
    List<MediaItemView>? queue,
    int? queueIndex,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    double? speed,
    double? volume,
    AspectRatioMode? aspectRatio,
    bool? isLocked,
    bool? audioOnlyMode,
    Duration? abStart,
    Duration? abEnd,
    bool clearAbRepeat = false,
    int? subtitleDelayMs,
    Duration? sleepTimerRemaining,
    bool clearSleepTimer = false,
    Tracks? tracks,
    AudioTrack? activeAudioTrack,
    SubtitleTrack? activeSubtitleTrack,
    String? errorMessage,
    bool clearError = false,
    bool? miniPlayerActive,
  }) {
    return ActiveVideoState(
      current: current ?? this.current,
      queue: queue ?? this.queue,
      queueIndex: queueIndex ?? this.queueIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      volume: volume ?? this.volume,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      isLocked: isLocked ?? this.isLocked,
      audioOnlyMode: audioOnlyMode ?? this.audioOnlyMode,
      abStart: clearAbRepeat ? null : (abStart ?? this.abStart),
      abEnd: clearAbRepeat ? null : (abEnd ?? this.abEnd),
      subtitleDelayMs: subtitleDelayMs ?? this.subtitleDelayMs,
      sleepTimerRemaining: clearSleepTimer ? null : (sleepTimerRemaining ?? this.sleepTimerRemaining),
      tracks: tracks ?? this.tracks,
      activeAudioTrack: activeAudioTrack ?? this.activeAudioTrack,
      activeSubtitleTrack: activeSubtitleTrack ?? this.activeSubtitleTrack,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      miniPlayerActive: miniPlayerActive ?? this.miniPlayerActive,
    );
  }
}

/// Manages media_kit video playback, enhancement properties, subtitles, A-B repeat,
/// frame step, screenshot, sleep timer, and resume position persistence in Drift.
class VideoPlaybackNotifier extends Notifier<ActiveVideoState> {
  Player? _player;
  VideoController? _videoController;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _sleepTimer;
  Timer? _persistTimer;
  bool _initialized = false;
  bool _disposed = false;
  bool _switching = false;
  int _openToken = 0;
  Duration? _pendingSeekTarget;
  DateTime? _seekGuardUntil;
  bool _sessionBound = false;
  bool _resumeAfterTransientInterruption = false;
  double? _preDuckVolume;
  int? _sampleRateHz;
  int? _channelCount;
  int _eqRetryLevel = 0;

  @override
  ActiveVideoState build() {
    _disposed = false;
    ref.onDispose(_disposeAll);
    return const ActiveVideoState();
  }

  VideoController? get videoController => _videoController;
  Player? get player => _player;

  Future<void> _activateAudioSession() async {
    try {
      final session = await AudioSession.instance;
      if (!_sessionBound) {
        _sessionBound = true;
        await session.configure(const AudioSessionConfiguration.music());
        _subs.add(session.interruptionEventStream.listen(_handleAudioInterruption));
        _subs.add(session.becomingNoisyEventStream.listen((_) {
          if (_disposed) return;
          _resumeAfterTransientInterruption = false;
          if (state.isPlaying) {
            unawaited(pause());
          }
        }));
      }
      await session.setActive(true);
    } catch (_) {}
  }

  void _handleAudioInterruption(AudioInterruptionEvent event) {
    if (_disposed) return;
    if (event.begin) {
      switch (event.type) {
        case AudioInterruptionType.duck:
          if (state.isPlaying && _preDuckVolume == null) {
            _preDuckVolume = state.volume;
            unawaited(_player?.setVolume((state.volume * 0.25).clamp(5.0, 35.0)));
          }
        case AudioInterruptionType.pause:
          if (state.isPlaying) {
            _resumeAfterTransientInterruption = true;
            unawaited(_pauseInternal(clearResumeFlag: false));
          }
        case AudioInterruptionType.unknown:
          _resumeAfterTransientInterruption = false;
          if (state.isPlaying) {
            unawaited(_pauseInternal(clearResumeFlag: true));
          }
      }
    } else {
      final restoreVol = _preDuckVolume;
      if (restoreVol != null) {
        _preDuckVolume = null;
        unawaited(
          _player?.setVolume(ref.read(audioDspProvider).effectivePlaybackVolume(restoreVol)),
        );
      }
      if (_resumeAfterTransientInterruption && state.current != null && !state.isPlaying) {
        _resumeAfterTransientInterruption = false;
        unawaited(play());
      }
    }
  }

  void _ensurePlayer() {
    if (_initialized && _player != null) return;
    try {
      final p = Player(
        configuration: const PlayerConfiguration(
          title: 'Vid4.org Video',
          bufferSize: 32 * 1024 * 1024,
        ),
      );
      _player = p;
      _videoController = VideoController(p);
      _initialized = true;
      if (p.platform is NativePlayer) {
        final native = p.platform as NativePlayer;
        unawaited(native.setProperty('volume-max', '200'));
        unawaited(native.setProperty('replaygain-clip', 'no'));
      }

      _subs.add(p.stream.audioParams.listen((params) {
        if (_disposed) return;
        final nextSr = params.sampleRate;
        final nextCh = params.channelCount;
        final changed = (nextSr != null && nextSr > 0 && nextSr != _sampleRateHz) ||
            (nextCh != null && nextCh > 0 && nextCh != _channelCount);
        if (nextSr != null && nextSr > 0) _sampleRateHz = nextSr;
        if (nextCh != null && nextCh > 0) _channelCount = nextCh;
        if (changed) {
          unawaited(applyDspSettings(ref.read(audioDspProvider), resetRetry: false));
        }
      }));
      _subs.add(p.stream.playing.listen((playing) {
        if (_disposed) return;
        state = state.copyWith(isPlaying: playing);
      }));
      _subs.add(p.stream.buffering.listen((buffering) {
        if (_disposed) return;
        state = state.copyWith(isBuffering: buffering);
      }));
      _subs.add(p.stream.position.listen((pos) {
        if (_disposed) return;
        final guardUntil = _seekGuardUntil;
        final target = _pendingSeekTarget;
        if (guardUntil != null && target != null) {
          if (DateTime.now().isBefore(guardUntil)) {
            if ((pos - target).abs() > const Duration(milliseconds: 900)) {
              return;
            }
            _seekGuardUntil = null;
            _pendingSeekTarget = null;
          } else {
            _seekGuardUntil = null;
            _pendingSeekTarget = null;
          }
        }
        state = state.copyWith(position: pos);
        _checkAbRepeat(pos);
      }));
      _subs.add(p.stream.duration.listen((dur) {
        if (_disposed || dur <= Duration.zero) return;
        state = state.copyWith(duration: dur);
      }));
      _subs.add(p.stream.tracks.listen((tracks) {
        if (_disposed) return;
        state = state.copyWith(tracks: tracks);
      }));
      _subs.add(p.stream.track.listen((track) {
        if (_disposed) return;
        state = state.copyWith(
          activeAudioTrack: track.audio,
          activeSubtitleTrack: track.subtitle,
        );
      }));
      _subs.add(p.stream.completed.listen((done) {
        if (_disposed || _switching || !done) return;
        if (state.queueIndex + 1 < state.queue.length) {
          next();
        }
      }));
      _subs.add(p.stream.error.listen((err) {
        if (_disposed || err.isEmpty) return;
        final lower = err.toLowerCase();
        if (lower.contains('lavfi') ||
            lower.contains('audio filter') ||
            lower.contains('equalizer') ||
            RegExp(r'\b(af|filter)\b').hasMatch(lower)) {
          unawaited(_retryCompatibleEq());
          return;
        }
        state = state.copyWith(errorMessage: err);
      }));

      _persistTimer?.cancel();
      _persistTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!_disposed) _persistProgress();
      });
    } catch (e) {
      _initialized = false;
      if (!_disposed) {
        state = state.copyWith(
          errorMessage: 'Playback engine unavailable: $e',
        );
      }
    }
  }

  Future<void> openMedia(
    MediaItemView item, {
    List<MediaItemView>? queue,
    bool resume = true,
  }) async {
    final token = ++_openToken;
    _switching = true;
    _pendingSeekTarget = null;
    _seekGuardUntil = null;
    _resumeAfterTransientInterruption = false;
    _preDuckVolume = null;
    _eqRetryLevel = 0;
    _ensurePlayer();
    await _activateAudioSession();
    final q = queue ?? [item];
    final idx = q.indexWhere((e) => e.file.id == item.file.id);
    state = state.copyWith(
      current: item,
      queue: q,
      queueIndex: idx >= 0 ? idx : 0,
      duration: Duration(milliseconds: item.file.durationMs),
      position: Duration(milliseconds: resume ? item.resumePositionMs : 0),
      clearError: true,
      clearAbRepeat: true,
      miniPlayerActive: false,
      subtitleDelayMs: 0,
    );

    final p = _player;
    final hasSource = item.file.uri.isNotEmpty || (item.file.contentUri?.isNotEmpty ?? false);
    if (p == null || !hasSource) {
      _switching = false;
      state = state.copyWith(
        errorMessage: 'No playable file path attached to this item.',
      );
      return;
    }

    try {
      await applyEnhancement(ref.read(videoEnhancementProvider));
      final bridge = ref.read(nativeMediaBridgeProvider);
      final targetUri = await bridge.resolvePlayablePath(
        item.file.uri,
        contentUri: item.file.contentUri,
      );
      if (_disposed || token != _openToken) return;
      if (targetUri.isEmpty) {
        state = state.copyWith(errorMessage: 'Could not open video file.');
        return;
      }
      await p.open(Media(targetUri), play: true);
      if (_disposed || token != _openToken) return;
      if (p.platform is NativePlayer) {
        try {
          await (p.platform as NativePlayer).setProperty('volume-max', '200');
          await (p.platform as NativePlayer).setProperty('replaygain-clip', 'no');
        } catch (_) {}
      }
      await applyDspSettings(ref.read(audioDspProvider));
      final prefs = ref.read(appPreferencesProvider);
      await p.setRate(prefs.defaultPlaybackSpeed);
      state = state.copyWith(speed: prefs.defaultPlaybackSpeed);
      if (resume && item.resumePositionMs > 3000) {
        await Future<void>.delayed(const Duration(milliseconds: 220));
        if (_disposed || token != _openToken) return;
        await p.seek(Duration(milliseconds: item.resumePositionMs));
      }
      await ref.read(mediaRepositoryProvider).savePlaybackProgress(
            mediaId: item.file.id,
            positionMs: resume ? item.resumePositionMs : 0,
            durationMs: item.file.durationMs,
            speed: state.speed,
            recordHistory: true,
          );
      if (!_disposed && token == _openToken && item.file.id > 0) {
        ref.read(libraryRevisionProvider.notifier).bump();
      }
    } catch (e) {
      if (!_disposed && token == _openToken) {
        state = state.copyWith(errorMessage: 'Failed to open video: $e');
      }
    } finally {
      if (token == _openToken) {
        _switching = false;
      }
    }
  }

  /// Transient self-healing fallback if an unusual track or ROM rejects a complex
  /// equalizer chain. Never mutates or disables the user's saved DSP settings.
  Future<void> _retryCompatibleEq() async {
    final p = _player;
    if (p == null || p.platform is! NativePlayer || _disposed) return;
    final native = p.platform as NativePlayer;
    if (_eqRetryLevel == 0) {
      _eqRetryLevel = 1;
      try {
        final fallbackChain = ref.read(audioDspProvider).toMpvAudioFilterChain(
              sampleRateHz: _sampleRateHz,
              channelCount: _channelCount,
              minimalFallback: true,
            );
        await native.setProperty('af', fallbackChain);
        return;
      } catch (_) {}
    }
    _eqRetryLevel = 2;
    try {
      await native.setProperty('af', '');
    } catch (_) {}
  }

  Future<void> playOrPause() async {
    final p = _player;
    _resumeAfterTransientInterruption = false;
    if (p != null) {
      if (!state.isPlaying) {
        await _activateAudioSession();
        await p.play();
      } else {
        await p.pause();
      }
    } else {
      state = state.copyWith(isPlaying: !state.isPlaying);
    }
    syncBackgroundNotification();
  }

  Future<void> pause() => _pauseInternal(clearResumeFlag: true);

  Future<void> _pauseInternal({required bool clearResumeFlag}) async {
    if (clearResumeFlag) _resumeAfterTransientInterruption = false;
    await _player?.pause();
    state = state.copyWith(isPlaying: false);
    await _persistProgress();
    syncBackgroundNotification();
  }

  Future<void> play() async {
    _resumeAfterTransientInterruption = false;
    await _activateAudioSession();
    await _player?.play();
    state = state.copyWith(isPlaying: true);
    syncBackgroundNotification();
  }

  void syncBackgroundNotification({bool forceShow = false}) {
    final cur = state.current;
    if (cur == null) return;
    final bgMode = ref.read(appPreferencesProvider).videoBackgroundMode;
    final shouldShow = forceShow ||
        state.audioOnlyMode ||
        (state.miniPlayerActive && bgMode == VideoBackgroundMode.backgroundAudio);
    if (!shouldShow) return;
    final isPriv = cur.file.isPrivate;
    ref.read(nativeMediaBridgeProvider).updateMediaNotification(
          title: isPriv ? 'Private Video' : cur.file.title,
          subtitle: isPriv
              ? 'Vid4.org Vault'
              : (state.isPlaying ? 'Background Audio · Video' : 'Paused · Video'),
          isPlaying: state.isPlaying,
          durationMs: state.duration.inMilliseconds,
          positionMs: state.position.inMilliseconds,
          mediaKind: 'video',
          isPrivate: isPriv,
        );
  }

  Future<void> hideBackgroundNotification() =>
      ref.read(nativeMediaBridgeProvider).hideMediaNotification();

  Future<void> seek(Duration target) async {
    final maxDur = state.duration > Duration.zero ? state.duration : target;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > maxDur ? maxDur : target);
    _pendingSeekTarget = clamped;
    _seekGuardUntil = DateTime.now().add(const Duration(milliseconds: 550));
    state = state.copyWith(position: clamped);
    await _player?.seek(clamped);
    syncBackgroundNotification();
  }

  Future<void> seekRelative(Duration delta) => seek(state.position + delta);

  Future<void> setSpeed(double rate) async {
    final clamped = rate.clamp(0.25, 4.0);
    state = state.copyWith(speed: clamped);
    await _player?.setRate(clamped);
  }

  Future<void> setVolume(double vol0to200) async {
    final clamped = vol0to200.clamp(0.0, 200.0);
    state = state.copyWith(volume: clamped);
    final dsp = ref.read(audioDspProvider);
    await _player?.setVolume(dsp.effectivePlaybackVolume(clamped));
  }

  /// Applies active sound profile DSP using universal equalizer-only libmpv filters,
  /// native volume headroom/preamp scaling, and built-in ReplayGain/downmix leveling.
  Future<void> applyDspSettings(AudioDspSettings dsp, {bool resetRetry = true}) async {
    final p = _player;
    if (p == null) return;
    if (resetRetry) _eqRetryLevel = 0;
    await p.setVolume(dsp.effectivePlaybackVolume(state.volume));
    if (p.platform is! NativePlayer) return;
    final native = p.platform as NativePlayer;
    try {
      final useMinimal = _eqRetryLevel == 1;
      final skipChain = _eqRetryLevel >= 2;
      final chain = (!skipChain && dsp.enabled && !dsp.safeDirectAudio)
          ? dsp.toMpvAudioFilterChain(
              sampleRateHz: _sampleRateHz,
              channelCount: _channelCount,
              minimalFallback: useMinimal,
            )
          : '';
      await native.setProperty('af', chain);
      final normalize = dsp.enabled && !dsp.safeDirectAudio && dsp.loudnessNormalization;
      final useRg = dsp.enabled && !dsp.safeDirectAudio && (dsp.replayGain || dsp.loudnessNormalization);
      await native.setProperty('replaygain', useRg ? 'track' : 'no');
      await native.setProperty('audio-normalize-downmix', normalize ? 'yes' : 'no');
    } catch (_) {
      await _retryCompatibleEq();
    }
  }

  void setAspectRatio(AspectRatioMode mode) {
    state = state.copyWith(aspectRatio: mode);
  }

  void toggleLock() {
    state = state.copyWith(isLocked: !state.isLocked);
  }

  void setFavoriteForId(int mediaId, bool isFavorite) {
    final cur = state.current;
    final nextCur = (cur != null && cur.file.id == mediaId)
        ? cur.copyWith(isFavorite: isFavorite)
        : cur;
    final nextQ = state.queue
        .map((e) => e.file.id == mediaId ? e.copyWith(isFavorite: isFavorite) : e)
        .toList();
    state = state.copyWith(current: nextCur, queue: nextQ);
  }

  void toggleAudioOnlyMode() {
    state = state.copyWith(audioOnlyMode: !state.audioOnlyMode);
    if (state.audioOnlyMode) {
      syncBackgroundNotification(forceShow: true);
    } else {
      hideBackgroundNotification();
    }
  }

  void setMiniPlayerActive(bool active) {
    state = state.copyWith(miniPlayerActive: active);
    if (active && ref.read(appPreferencesProvider).videoBackgroundMode == VideoBackgroundMode.backgroundAudio) {
      syncBackgroundNotification(forceShow: true);
    } else if (!active && !state.audioOnlyMode) {
      hideBackgroundNotification();
    }
  }

  Future<void> setAudioTrack(AudioTrack track) async {
    await _player?.setAudioTrack(track);
    state = state.copyWith(activeAudioTrack: track);
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    await _player?.setSubtitleTrack(track);
    state = state.copyWith(activeSubtitleTrack: track);
  }

  Future<void> loadExternalSubtitle(String path) async {
    await _player?.setSubtitleTrack(SubtitleTrack.uri(path));
  }

  Future<void> setSubtitleDelayMs(int delayMs) async {
    state = state.copyWith(subtitleDelayMs: delayMs);
    final p = _player;
    if (p != null && p.platform is NativePlayer) {
      await (p.platform as NativePlayer).setProperty(
        'sub-delay',
        (delayMs / 1000.0).toStringAsFixed(3),
      );
    }
  }

  Future<void> stepFrame({bool forward = true}) async {
    final p = _player;
    if (p != null && p.platform is NativePlayer) {
      await p.pause();
      await (p.platform as NativePlayer).command([forward ? 'frame-step' : 'frame-back-step']);
    } else {
      await seekRelative(Duration(milliseconds: forward ? 33 : -33));
    }
  }

  Future<Uint8List?> takeScreenshot() async {
    final p = _player;
    if (p == null) return null;
    try {
      return await p.screenshot();
    } catch (_) {
      return null;
    }
  }

  Future<void> applyEnhancement(VideoEnhancementSettings settings) async {
    final p = _player;
    if (p == null || p.platform is! NativePlayer) return;
    final native = p.platform as NativePlayer;
    for (final entry in settings.toMpvProperties().entries) {
      try {
        await native.setProperty(entry.key, entry.value);
      } catch (_) {}
    }
  }

  void setAbRepeatPoint() {
    if (state.abStart == null) {
      state = state.copyWith(abStart: state.position);
    } else if (state.abEnd == null) {
      if (state.position > state.abStart!) {
        state = state.copyWith(abEnd: state.position);
      }
    } else {
      state = state.copyWith(clearAbRepeat: true);
    }
  }

  void clearAbRepeat() => state = state.copyWith(clearAbRepeat: true);

  void _checkAbRepeat(Duration pos) {
    final start = state.abStart;
    final end = state.abEnd;
    if (start != null && end != null && pos >= end) {
      _player?.seek(start);
    }
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null || duration <= Duration.zero) {
      state = state.copyWith(clearSleepTimer: true);
      return;
    }
    state = state.copyWith(sleepTimerRemaining: duration);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final rem = state.sleepTimerRemaining;
      if (rem == null || rem <= const Duration(seconds: 1)) {
        timer.cancel();
        state = state.copyWith(clearSleepTimer: true);
        _player?.pause();
      } else {
        state = state.copyWith(sleepTimerRemaining: rem - const Duration(seconds: 1));
      }
    });
  }

  Future<void> next() async {
    if (state.queueIndex + 1 < state.queue.length) {
      await openMedia(state.queue[state.queueIndex + 1], queue: state.queue);
    }
  }

  Future<void> previous() async {
    if (state.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
    } else if (state.queueIndex > 0) {
      await openMedia(state.queue[state.queueIndex - 1], queue: state.queue);
    }
  }

  Future<void> stopAndClose() async {
    _pendingSeekTarget = null;
    _seekGuardUntil = null;
    await _persistProgress();
    await _player?.stop();
    await hideBackgroundNotification();
    state = const ActiveVideoState();
  }

  /// Stops and clears playback if the active video belongs to Private Folder.
  void stopIfPrivate() {
    if (!ref.mounted) return;
    if (state.current?.file.isPrivate ?? false) {
      stopAndClose();
    }
  }

  Future<void> _persistProgress() async {
    final cur = state.current;
    if (cur == null) return;
    try {
      await ref.read(mediaRepositoryProvider).savePlaybackProgress(
            mediaId: cur.file.id,
            positionMs: state.position.inMilliseconds,
            durationMs: state.duration.inMilliseconds > 0
                ? state.duration.inMilliseconds
                : cur.file.durationMs,
            speed: state.speed,
          );
    } catch (_) {}
  }

  void _disposeAll() {
    _disposed = true;
    _openToken++;
    _sleepTimer?.cancel();
    _persistTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
  }
}

final videoPlaybackProvider =
    NotifierProvider<VideoPlaybackNotifier, ActiveVideoState>(
  VideoPlaybackNotifier.new,
);
