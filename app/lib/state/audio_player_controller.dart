import 'dart:async';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import '../data/repositories/media_repository.dart';
import '../domain/models/app_models.dart';
import '../domain/models/audio_dsp_settings.dart';
import 'app_providers.dart';

class ActiveAudioState {
  const ActiveAudioState({
    this.current,
    this.queue = const [],
    this.queueIndex = 0,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.volume = 100.0,
    this.shuffle = false,
    this.repeatMode = RepeatMode.off,
    this.sleepTimerRemaining,
    this.lyrics = const [],
    this.visualizerBars = const [],
    this.errorMessage,
  });

  final MediaItemView? current;
  final List<MediaItemView> queue;
  final int queueIndex;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final double volume;
  final bool shuffle;
  final RepeatMode repeatMode;
  final Duration? sleepTimerRemaining;
  final List<LyricLine> lyrics;
  final List<double> visualizerBars;
  final String? errorMessage;

  bool get hasTrack => current != null;
  bool get isVolumeBoosted => volume > 100.5;

  ActiveAudioState copyWith({
    MediaItemView? current,
    List<MediaItemView>? queue,
    int? queueIndex,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? shuffle,
    RepeatMode? repeatMode,
    Duration? sleepTimerRemaining,
    bool clearSleepTimer = false,
    List<LyricLine>? lyrics,
    List<double>? visualizerBars,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ActiveAudioState(
      current: current ?? this.current,
      queue: queue ?? this.queue,
      queueIndex: queueIndex ?? this.queueIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      volume: volume ?? this.volume,
      shuffle: shuffle ?? this.shuffle,
      repeatMode: repeatMode ?? this.repeatMode,
      sleepTimerRemaining: clearSleepTimer ? null : (sleepTimerRemaining ?? this.sleepTimerRemaining),
      lyrics: lyrics ?? this.lyrics,
      visualizerBars: visualizerBars ?? this.visualizerBars,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages media_kit audio playback with Android audio focus (audio_session),
/// safe direct output fallback (bypasses lavfi filters when flat or if a filter fails),
/// content:// fd:// resolution, queue management, LRC lyrics, sleep timer, and visualizer.
class AudioPlaybackNotifier extends Notifier<ActiveAudioState> {
  Player? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _vizTimer;
  Timer? _sleepTimer;
  bool _initialized = false;
  bool _disposed = false;
  bool _switchingTrack = false;
  int _trackToken = 0;
  double _phase = 0;
  Duration? _pendingSeekTarget;
  DateTime? _seekGuardUntil;
  bool _sessionBound = false;
  bool _resumeAfterTransientInterruption = false;
  double? _preDuckVolume;
  int? _sampleRateHz;
  int? _channelCount;
  int _eqRetryLevel = 0; // 0 = full chain, 1 = minimal 5-band core, 2 = flat for current track only

  @override
  ActiveAudioState build() {
    _disposed = false;
    ref.onDispose(_dispose);
    return ActiveAudioState(visualizerBars: List<double>.filled(24, 0.12));
  }

  void _ensurePlayer() {
    if (_initialized && _player != null) return;
    try {
      final p = Player(
        configuration: const PlayerConfiguration(
          title: 'Vid4.org Audio',
          logLevel: MPVLogLevel.warn,
        ),
      );
      _player = p;
      _initialized = true;

      if (p.platform is NativePlayer) {
        final native = p.platform as NativePlayer;
        unawaited(native.setProperty('vid', 'no'));
        unawaited(native.setProperty('volume-max', '200'));
        unawaited(native.setProperty('replaygain-clip', 'no'));
        unawaited(native.setProperty('af', ''));
      }
      unawaited(p.setVolume(ref.read(audioDspProvider).effectivePlaybackVolume(state.volume)));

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
        state = state.copyWith(isPlaying: playing, isLoading: false);
        _toggleViz(playing);
        _syncNotification();
      }));
      _subs.add(p.stream.buffering.listen((buffering) {
        if (_disposed) return;
        if (!state.isPlaying && buffering) {
          state = state.copyWith(isLoading: true);
        } else if (!buffering) {
          state = state.copyWith(isLoading: false);
        }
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
      }));
      _subs.add(p.stream.duration.listen((dur) {
        if (_disposed || dur <= Duration.zero) return;
        final changed = (dur - state.duration).abs() > const Duration(milliseconds: 500);
        state = state.copyWith(duration: dur);
        if (changed) _syncNotification();
      }));
      _subs.add(p.stream.completed.listen((done) {
        if (_disposed || _switchingTrack || !done || state.current == null) return;
        _onTrackCompleted();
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
        state = state.copyWith(errorMessage: err, isLoading: false);
      }));
    } catch (e) {
      _initialized = false;
      if (!_disposed) {
        state = state.copyWith(
          errorMessage: 'Unable to start audio engine: $e',
          isLoading: false,
        );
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
            final ducked = (state.volume * 0.25).clamp(5.0, 35.0);
            unawaited(_player?.setVolume(ducked));
          }
        case AudioInterruptionType.pause:
          if (state.isPlaying) {
            _resumeAfterTransientInterruption = true;
            unawaited(_pauseInternal(clearResumeFlag: false));
          }
        case AudioInterruptionType.unknown:
          // Another app (YouTube, Reels, Spotify, WhatsApp voice note) took focus — auto-pause.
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

  Future<void> playTrack(MediaItemView track, {List<MediaItemView>? queue}) async {
    final token = ++_trackToken;
    _switchingTrack = true;
    _pendingSeekTarget = null;
    _seekGuardUntil = null;
    _resumeAfterTransientInterruption = false;
    _preDuckVolume = null;
    _eqRetryLevel = 0;
    _ensurePlayer();
    await _activateAudioSession();
    if (_disposed || token != _trackToken) return;

    final q = queue ?? (state.queue.isEmpty ? [track] : state.queue);
    final idx = q.indexWhere((e) => e.file.id == track.file.id);
    final lyricsRaw = track.metadata?.lyricsLrc ?? '';
    final parsedLyrics = lyricsRaw.isNotEmpty ? LyricLine.parseLrc(lyricsRaw) : const <LyricLine>[];

    state = state.copyWith(
      current: track,
      queue: q,
      queueIndex: idx >= 0 ? idx : 0,
      duration: Duration(milliseconds: track.file.durationMs),
      position: Duration.zero,
      lyrics: parsedLyrics,
      isLoading: true,
      clearError: true,
    );
    _syncNotification();

    try {
      await ref.read(mediaRepositoryProvider).savePlaybackProgress(
            mediaId: track.file.id,
            positionMs: 0,
            durationMs: track.file.durationMs,
            recordHistory: true,
          );
      if (!_disposed && track.file.id > 0) {
        ref.read(libraryRevisionProvider.notifier).bump();
      }
    } catch (_) {}

    final p = _player;
    final hasSource = track.file.uri.isNotEmpty || (track.file.contentUri?.isNotEmpty ?? false);
    if (p == null || !hasSource) {
      if (token == _trackToken) _switchingTrack = false;
      if (!_disposed) {
        state = state.copyWith(
          isPlaying: false,
          isLoading: false,
          errorMessage: 'No playable audio file found for "${track.file.title}".',
        );
      }
      return;
    }

    try {
      await applyDspSettings(ref.read(audioDspProvider));
      final bridge = ref.read(nativeMediaBridgeProvider);
      final targetUri = await bridge.resolvePlayablePath(
        track.file.uri,
        contentUri: track.file.contentUri,
      );
      if (_disposed || token != _trackToken) return;
      if (targetUri.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Could not open audio file. Check Storage permissions.',
        );
        return;
      }
      await p.open(Media(targetUri), play: true);
    } catch (e) {
      if (!_disposed && token == _trackToken) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Could not play track: $e',
        );
      }
    } finally {
      if (token == _trackToken) _switchingTrack = false;
    }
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
      await native.setProperty('gapless-audio', dsp.gaplessPlayback ? 'yes' : 'no');
      final normalize = dsp.enabled && !dsp.safeDirectAudio && dsp.loudnessNormalization;
      final useRg = dsp.enabled && !dsp.safeDirectAudio && (dsp.replayGain || dsp.loudnessNormalization);
      await native.setProperty('replaygain', useRg ? 'track' : 'no');
      await native.setProperty('audio-normalize-downmix', normalize ? 'yes' : 'no');
    } catch (_) {
      await _retryCompatibleEq();
    }
  }

  Future<void> playOrPause() async {
    final p = _player;
    if (p == null || state.current == null) return;
    _resumeAfterTransientInterruption = false;
    if (!state.isPlaying) {
      await _activateAudioSession();
      await p.play();
    } else {
      await p.pause();
    }
    _syncNotification();
  }

  Future<void> play() async {
    final p = _player;
    if (p == null || state.current == null) return;
    _resumeAfterTransientInterruption = false;
    await _activateAudioSession();
    await p.play();
    _syncNotification();
  }

  Future<void> pause() => _pauseInternal(clearResumeFlag: true);

  Future<void> _pauseInternal({required bool clearResumeFlag}) async {
    if (clearResumeFlag) _resumeAfterTransientInterruption = false;
    await _player?.pause();
    state = state.copyWith(isPlaying: false);
    _syncNotification();
  }

  void _syncNotification() {
    final cur = state.current;
    if (cur == null) return;
    final isPriv = cur.file.isPrivate;
    ref.read(nativeMediaBridgeProvider).updateMediaNotification(
          title: isPriv ? 'Private Audio' : cur.file.title,
          subtitle: isPriv ? 'Vid4.org Vault' : (cur.metadata?.artist ?? cur.file.folderName),
          isPlaying: state.isPlaying,
          durationMs: state.duration.inMilliseconds,
          positionMs: state.position.inMilliseconds,
          mediaKind: 'audio',
          isPrivate: isPriv,
        );
  }

  Future<void> setVolume(double vol0to200) async {
    final clamped = vol0to200.clamp(0.0, 200.0);
    state = state.copyWith(volume: clamped);
    final dsp = ref.read(audioDspProvider);
    await _player?.setVolume(dsp.effectivePlaybackVolume(clamped));
  }

  Future<void> seek(Duration target) async {
    final maxDur = state.duration > Duration.zero ? state.duration : target;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > maxDur ? maxDur : target);
    _pendingSeekTarget = clamped;
    _seekGuardUntil = DateTime.now().add(const Duration(milliseconds: 550));
    state = state.copyWith(position: clamped);
    await _player?.seek(clamped);
    _syncNotification();
  }

  void clearError() => state = state.copyWith(clearError: true);

  void toggleShuffle() => state = state.copyWith(shuffle: !state.shuffle);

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

  void cycleRepeatMode() {
    final next = switch (state.repeatMode) {
      RepeatMode.off => RepeatMode.all,
      RepeatMode.all => RepeatMode.one,
      RepeatMode.one => RepeatMode.off,
    };
    state = state.copyWith(repeatMode: next);
  }

  void addToQueue(MediaItemView item) {
    final nextQ = [...state.queue, item];
    state = state.copyWith(queue: nextQ);
  }

  void removeFromQueue(int index) {
    if (index < 0 || index >= state.queue.length) return;
    final nextQ = List<MediaItemView>.from(state.queue)..removeAt(index);
    var nextIdx = state.queueIndex;
    if (index < nextIdx) nextIdx--;
    state = state.copyWith(queue: nextQ, queueIndex: nextIdx.clamp(0, math.max(0, nextQ.length - 1)));
  }

  Future<void> next() async {
    if (state.queue.isEmpty) return;
    if (state.shuffle && state.queue.length > 1) {
      final rng = math.Random();
      var pick = state.queueIndex;
      while (pick == state.queueIndex) {
        pick = rng.nextInt(state.queue.length);
      }
      await playTrack(state.queue[pick], queue: state.queue);
      return;
    }
    if (state.queueIndex + 1 < state.queue.length) {
      await playTrack(state.queue[state.queueIndex + 1], queue: state.queue);
    } else if (state.repeatMode == RepeatMode.all) {
      await playTrack(state.queue.first, queue: state.queue);
    }
  }

  Future<void> previous() async {
    if (state.queue.isEmpty) return;
    if (state.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
    } else if (state.queueIndex > 0) {
      await playTrack(state.queue[state.queueIndex - 1], queue: state.queue);
    }
  }

  void _onTrackCompleted() {
    if (state.repeatMode == RepeatMode.one) {
      seek(Duration.zero);
      _player?.play();
    } else {
      next();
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
        state = state.copyWith(clearSleepTimer: true, isPlaying: false);
        _toggleViz(false);
        _player?.pause();
      } else {
        state = state.copyWith(sleepTimerRemaining: rem - const Duration(seconds: 1));
      }
    });
  }

  void _toggleViz(bool active) {
    _vizTimer?.cancel();
    if (!active) {
      if (!_disposed) {
        state = state.copyWith(visualizerBars: List<double>.filled(24, 0.12));
      }
      return;
    }
    _vizTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_disposed) return;
      _phase += 0.42;
      final dsp = ref.read(audioDspProvider);
      final bars = List<double>.generate(24, (i) {
        final norm = i / 23;
        final eqIdx = (norm * (dsp.activeBands.length - 1)).round();
        final eqBoost = dsp.enabled && !dsp.safeDirectAudio
            ? (1.0 + dsp.activeBands[eqIdx] / 24.0).clamp(0.55, 1.5)
            : 1.0;
        final wave = (math.sin(_phase + i * 0.48).abs() * 0.52 +
                math.sin(_phase * 0.63 + i * 0.21).abs() * 0.36 +
                0.09) *
            eqBoost;
        return wave.clamp(0.10, 1.0);
      });
      state = state.copyWith(visualizerBars: bars);
    });
  }

  void stop() {
    _trackToken++;
    _pendingSeekTarget = null;
    _seekGuardUntil = null;
    _resumeAfterTransientInterruption = false;
    _preDuckVolume = null;
    _toggleViz(false);
    _player?.stop();
    ref.read(nativeMediaBridgeProvider).hideMediaNotification();
    state = ActiveAudioState(visualizerBars: List<double>.filled(24, 0.12));
  }

  /// Stops and clears playback if the active audio track belongs to Private Folder.
  void stopIfPrivate() {
    if (!ref.mounted) return;
    if (state.current?.file.isPrivate ?? false) {
      stop();
    }
  }

  void _dispose() {
    _disposed = true;
    _trackToken++;
    _vizTimer?.cancel();
    _sleepTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player?.dispose();
  }
}

final audioPlaybackProvider =
    NotifierProvider<AudioPlaybackNotifier, ActiveAudioState>(
  AudioPlaybackNotifier.new,
);
