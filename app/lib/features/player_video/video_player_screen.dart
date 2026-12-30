import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../core/constants/media_formats.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_models.dart';
import '../../domain/models/audio_dsp_settings.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import 'video_enhancement_sheet.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  bool _showControls = true;
  bool _landscape = true;
  double _zoomScale = 1.0;
  double _baseScale = 1.0;
  double _brightness = 0.6;
  double _volume = 0.7;
  double? _scrubMs;
  double _savedSpeedBeforeHold = 1.0;
  bool _speedBoostActive = false;

  String? _hudLabel;
  IconData? _hudIcon;
  double? _hudProgress;
  bool _hudIsBoosted = false;
  Timer? _hudTimer;
  Timer? _autoHideTimer;

  // Vertical/horizontal drag tracking
  Offset? _dragStart;
  String? _dragAxis; // 'brightness' | 'volume' | 'seek'
  Duration _seekStartPos = Duration.zero;
  double _brightnessStart = 0.6;
  double _volumeStart = 0.7;
  bool _hwPinnedMax = false;
  int _activePointers = 0;
  int _lastGestureDispatchMs = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    _loadHardwareLevels();
    _scheduleHide();
  }

  Future<void> _loadHardwareLevels() async {
    final bridge = ref.read(nativeMediaBridgeProvider);
    final b = await bridge.getBrightness();
    final v = await bridge.getVolume();
    final videoVol = ref.read(videoPlaybackProvider).volume;
    if (!mounted) return;
    setState(() {
      _brightness = b;
      if (v >= 0.99 && videoVol > 100.5) {
        _volume = (videoVol / 100.0).clamp(1.0, 2.0);
        _hwPinnedMax = true;
      } else {
        _volume = v;
        _hwPinnedMax = v >= 0.99;
      }
    });
  }

  @override
  void dispose() {
    _hudTimer?.cancel();
    _autoHideTimer?.cancel();
    _activePointers = 0;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _scheduleHide() {
    _autoHideTimer?.cancel();
    _autoHideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _showControls) {
        setState(() => _showControls = false);
      }
    });
  }

  void _showHud(String label, IconData icon, {double? progress, bool boosted = false}) {
    _hudTimer?.cancel();
    setState(() {
      _hudLabel = label;
      _hudIcon = icon;
      _hudProgress = progress;
      _hudIsBoosted = boosted;
    });
    _hudTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) {
        setState(() {
          _hudLabel = null;
          _hudIcon = null;
          _hudProgress = null;
          _hudIsBoosted = false;
        });
      }
    });
  }

  void _toggleOrientation() {
    setState(() => _landscape = !_landscape);
    if (_landscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  BoxFit _boxFitFor(AspectRatioMode mode) {
    return switch (mode) {
      AspectRatioMode.fit => BoxFit.contain,
      AspectRatioMode.fill => BoxFit.fill,
      AspectRatioMode.crop => BoxFit.cover,
      AspectRatioMode.stretch => BoxFit.fill,
      AspectRatioMode.original => BoxFit.none,
    };
  }

  Future<void> _handleDoubleTap(TapDownDetails details, double width) async {
    final g = ref.read(gestureSettingsProvider);
    final video = ref.read(videoPlaybackProvider);
    if (video.isLocked) return;
    final left = details.localPosition.dx < width / 2;
    if (left && g.doubleTapSeekLeft) {
      await ref.read(videoPlaybackProvider.notifier).seekRelative(Duration(seconds: -g.seekStepSeconds));
      _showHud('-${g.seekStepSeconds}s', Icons.fast_rewind_rounded);
    } else if (!left && g.doubleTapSeekRight) {
      await ref.read(videoPlaybackProvider.notifier).seekRelative(Duration(seconds: g.seekStepSeconds));
      _showHud('+${g.seekStepSeconds}s', Icons.fast_forward_rounded);
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _dragStart = details.focalPoint;
    _dragAxis = null;
    _baseScale = _zoomScale;
    _seekStartPos = ref.read(videoPlaybackProvider).position;
    _brightnessStart = _brightness;
    _volumeStart = _volume;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size size) {
    final g = ref.read(gestureSettingsProvider);
    final video = ref.read(videoPlaybackProvider);
    if (video.isLocked) return;

    if (details.pointerCount >= 2 && (g.pinchZoom || g.pinchFit)) {
      final target = (_baseScale * details.scale).clamp(1.0, 3.0);
      if (details.scale > 1.0 && g.pinchZoom) {
        setState(() => _zoomScale = target);
        _showHud('${(target * 100).round()}% zoom', Icons.zoom_in_rounded);
      } else if (details.scale < 1.0 && g.pinchFit) {
        setState(() => _zoomScale = target);
        _showHud(target <= 1.05 ? 'Fit to screen' : '${(target * 100).round()}%', Icons.fit_screen_rounded);
      }
      return;
    }

    if (_dragStart == null) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final canDispatch = nowMs - _lastGestureDispatchMs >= 75;
    final delta = details.focalPoint - _dragStart!;
    final sens = g.sensitivity;

    _dragAxis ??= delta.dx.abs() > delta.dy.abs()
        ? (delta.dx.abs() > 16 ? 'seek' : null)
        : (delta.dy.abs() > 16
            ? (_dragStart!.dx < size.width / 2 ? 'brightness' : 'volume')
            : null);

    if (_dragAxis == 'brightness' && g.verticalSwipeBrightness) {
      final next = (_brightnessStart - (delta.dy / size.height) * 1.4 * sens).clamp(0.01, 1.0);
      _brightness = next;
      if (canDispatch) {
        _lastGestureDispatchMs = nowMs;
        ref.read(nativeMediaBridgeProvider).setBrightness(next);
      }
      _showHud('Brightness ${(next * 100).round()}%', Icons.brightness_6_rounded, progress: next);
    } else if (_dragAxis == 'volume' && g.verticalSwipeVolume) {
      // 0.0 -> 1.0 drives device media volume (0-100%); 1.0 -> 2.0 drives software boost (101-200%).
      final next = (_volumeStart - (delta.dy / size.height) * 2.2 * sens).clamp(0.0, 2.0);
      _volume = next;
      final pct = (next * 100).round();
      final isBoost = next > 1.005;
      if (canDispatch) {
        _lastGestureDispatchMs = nowMs;
        final bridge = ref.read(nativeMediaBridgeProvider);
        final ctrl = ref.read(videoPlaybackProvider.notifier);
        if (isBoost) {
          if (!_hwPinnedMax) {
            _hwPinnedMax = true;
            bridge.setVolume(1.0);
          }
          ctrl.setVolume(next * 100.0);
        } else {
          _hwPinnedMax = false;
          bridge.setVolume(next).then((handled) {
            if (!handled && mounted) {
              ctrl.setVolume(next * 100.0);
            } else if (mounted && ref.read(videoPlaybackProvider).volume > 100.5) {
              ctrl.setVolume(100.0);
            }
          });
        }
      }
      _showHud(
        isBoost ? 'Boost $pct%' : (pct == 0 ? 'Muted' : 'Volume $pct%'),
        isBoost
            ? Icons.campaign_rounded
            : (pct == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded),
        progress: next / 2.0,
        boosted: isBoost,
      );
    } else if (_dragAxis == 'seek' && g.horizontalSwipeSeek) {
      final shiftSec = (delta.dx / size.width) * 120 * sens;
      final target = _seekStartPos + Duration(milliseconds: (shiftSec * 1000).round());
      if (canDispatch) {
        _lastGestureDispatchMs = nowMs;
        ref.read(videoPlaybackProvider.notifier).seek(target);
      }
      _showHud(
        Formatters.durationFromDuration(target),
        delta.dx >= 0 ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded,
      );
    }
  }

  void _openTracksSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final video = ref.read(videoPlaybackProvider);
        final ctrl = ref.read(videoPlaybackProvider.notifier);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              shrinkWrap: true,
            children: [
              const Text('Audio & Subtitles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const Text('Audio Tracks', style: TextStyle(fontWeight: FontWeight.w600)),
              if (video.tracks.audio.isEmpty)
                const ListTile(title: Text('Default track'), subtitle: Text('No alternate audio tracks detected')),
              for (final t in video.tracks.audio)
                ListTile(
                  title: Text(t.title ?? t.language ?? t.id),
                  trailing: video.activeAudioTrack?.id == t.id ? const Icon(Icons.check_rounded, color: AppTheme.electricVioletBright) : null,
                  onTap: () {
                    ctrl.setAudioTrack(t);
                    Navigator.pop(ctx);
                  },
                ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtitles', style: TextStyle(fontWeight: FontWeight.w600)),
                  TextButton.icon(
                    onPressed: () async {
                      final res = await FilePicker.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: MediaFormats.subtitleExtensions,
                      );
                      final path = res.firstOrNull?.path;
                      if (path != null) {
                        await ctrl.loadExternalSubtitle(path);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Load external'),
                  ),
                ],
              ),
              for (final s in video.tracks.subtitle)
                ListTile(
                  title: Text(s.title ?? s.language ?? s.id),
                  trailing: video.activeSubtitleTrack?.id == s.id ? const Icon(Icons.check_rounded, color: AppTheme.electricVioletBright) : null,
                  onTap: () {
                    ctrl.setSubtitleTrack(s);
                    Navigator.pop(ctx);
                  },
                ),
              const SizedBox(height: 8),
              Consumer(
                builder: (_, ref, _) {
                  final delay = ref.watch(videoPlaybackProvider).subtitleDelayMs;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Subtitle Sync Offset: ${delay}ms'),
                      Slider(
                        value: delay.toDouble().clamp(-5000, 5000),
                        min: -5000,
                        max: 5000,
                        divisions: 100,
                        onChanged: (v) => ctrl.setSubtitleDelayMs(v.round()),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        );
      },
    );
  }

  void _openSpeedSheet() {
    final current = ref.read(videoPlaybackProvider).speed;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const SizedBox(
                width: double.infinity,
                child: Text('Playback Speed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              for (final s in MediaFormats.playbackSpeeds)
                ChoiceChip(
                  label: Text('${s}x'),
                  selected: (current - s).abs() < 0.01,
                  onSelected: (_) {
                    ref.read(videoPlaybackProvider.notifier).setSpeed(s);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSleepTimerSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Sleep Timer', style: TextStyle(fontWeight: FontWeight.w700))),
              for (final mins in [0, 10, 15, 30, 45, 60, 90])
                ListTile(
                  title: Text(mins == 0 ? 'Off' : '$mins minutes'),
                  onTap: () {
                    ref.read(videoPlaybackProvider.notifier).setSleepTimer(
                          mins == 0 ? null : Duration(minutes: mins),
                        );
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCodecInfoSheet() {
    final item = ref.read(videoPlaybackProvider).current;
    final enh = ref.read(videoEnhancementProvider);
    if (item == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Media & Decoder Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _infoRow('Filename', item.file.fileName),
              _infoRow('Format', item.file.format.toUpperCase()),
              _infoRow('Resolution', Formatters.resolution(item.file.width, item.file.height)),
              _infoRow('File size', Formatters.fileSize(item.file.fileSize)),
              _infoRow('Duration', Formatters.duration(item.file.durationMs)),
              _infoRow('Folder', item.file.folderPath),
              _infoRow('Video Codec', item.metadata?.videoCodec ?? 'Probed at playback (libmpv)'),
              _infoRow('Audio Codec', item.metadata?.audioCodec ?? 'Probed at playback (libmpv)'),
              _infoRow('Decoding', enh.hardwareAcceleration ? 'Hardware preferred (SW fallback)' : 'Software decoding'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(
                k,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
              ),
            ),
            Expanded(child: Text(v, style: const TextStyle(fontSize: 12.5))),
          ],
        ),
      );

  Future<void> _exitPlayer() async {
    final bgMode = ref.read(appPreferencesProvider).videoBackgroundMode;
    final ctrl = ref.read(videoPlaybackProvider.notifier);
    final video = ref.read(videoPlaybackProvider);
    if (video.audioOnlyMode || bgMode == VideoBackgroundMode.backgroundAudio) {
      ctrl.setMiniPlayerActive(true);
      ctrl.syncBackgroundNotification(forceShow: true);
    } else if (bgMode == VideoBackgroundMode.miniPlayer) {
      ctrl.setMiniPlayerActive(true);
    } else {
      await ctrl.pause();
      ctrl.setMiniPlayerActive(false);
    }
    if (mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  void _openSoundSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (_, ref, _) {
          final video = ref.watch(videoPlaybackProvider);
          final dsp = ref.watch(audioDspProvider);
          final ctrl = ref.read(videoPlaybackProvider.notifier);
          final cs = Theme.of(ctx).colorScheme;
          final volPct = video.volume.round();
          final boosted = video.isVolumeBoosted;

          Future<void> setTargetVolume(double pct) async {
            final target = pct.clamp(0.0, 200.0);
            _volume = target / 100.0;
            final bridge = ref.read(nativeMediaBridgeProvider);
            if (target > 100.5) {
              if (!_hwPinnedMax) {
                _hwPinnedMax = true;
                await bridge.setVolume(1.0);
              }
            } else {
              _hwPinnedMax = false;
            }
            await ctrl.setVolume(target);
          }

          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Video Sound & Boost',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: boosted
                              ? AppTheme.accent.withValues(alpha: 0.16)
                              : cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          boosted ? '$volPct% Boost' : '$volPct%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: boosted ? AppTheme.accent : cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    boosted
                        ? 'Software boost active above 100% with soft anti-clipping limiter.'
                        : 'Slide past 100% to amplify quiet videos up to 200%.',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  SliderTheme(
                    data: SliderTheme.of(ctx).copyWith(
                      activeTrackColor: boosted ? AppTheme.accent : cs.onSurface,
                      thumbColor: boosted ? AppTheme.accent : cs.onSurface,
                    ),
                    child: Slider(
                      value: video.volume.clamp(0.0, 200.0),
                      min: 0,
                      max: 200,
                      divisions: 40,
                      label: '$volPct%',
                      onChanged: (v) {
                        setTargetVolume(v);
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0%', style: TextStyle(fontSize: 11)),
                        Text('100% Normal', style: TextStyle(fontSize: 11)),
                        Text('200% Max', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preset in [0, 50, 100, 150, 200])
                        ChoiceChip(
                          label: Text(preset == 0 ? 'Mute' : '$preset%'),
                          selected: (video.volume - preset).abs() < 3,
                          onSelected: (_) => setTargetVolume(preset.toDouble()),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('Sound Mode', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final profile in SoundProfile.builtIn)
                        ChoiceChip(
                          label: Text(profile.name),
                          selected: (dsp.activePreset == 'Flat' ? 'Balanced' : dsp.activePreset) == profile.name,
                          onSelected: (_) async {
                            final next = dsp.applyProfile(profile);
                            await ref.read(audioDspProvider.notifier).update(next);
                            await ctrl.applyDspSettings(next);
                            await ref.read(audioPlaybackProvider.notifier).applyDspSettings(next);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/equalizer');
                    },
                    icon: const Icon(Icons.equalizer_rounded, size: 18),
                    label: const Text('Open Full Sound Controls'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openMoreSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (_, ref, _) {
          final video = ref.watch(videoPlaybackProvider);
          final prefs = ref.watch(appPreferencesProvider);
          final ctrl = ref.read(videoPlaybackProvider.notifier);
          return SafeArea(
            top: false,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text('Player Options', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                ListTile(
                  leading: const Icon(Icons.headphones_rounded, color: AppTheme.electricVioletBright),
                  title: Text(video.audioOnlyMode ? 'Return to Video' : 'Play as Background Audio'),
                  subtitle: const Text('Continues in status bar even when app is closed'),
                  onTap: () {
                    ctrl.toggleAudioOnlyMode();
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.picture_in_picture_alt_rounded, color: AppTheme.electricVioletBright),
                  title: const Text('Picture-in-Picture'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final ok = await ref.read(nativeMediaBridgeProvider).enterPiP();
                    if (!ok && mounted) {
                      ctrl.setMiniPlayerActive(true);
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.repeat_rounded, color: AppTheme.electricVioletBright),
                  title: Text(
                    video.abStart == null
                        ? 'Set A-B Repeat Start'
                        : (video.abEnd == null ? 'Set A-B Repeat End' : 'Disable A-B Repeat'),
                  ),
                  onTap: () {
                    ctrl.setAbRepeatPoint();
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.burst_mode_outlined, color: AppTheme.electricVioletBright),
                  title: const Text('Step Frame'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Previous frame',
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () => ctrl.stepFrame(forward: false),
                      ),
                      IconButton(
                        tooltip: 'Next frame',
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () => ctrl.stepFrame(forward: true),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.electricVioletBright),
                  title: const Text('Capture Frame'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final bytes = await ctrl.takeScreenshot();
                    _showHud(
                      bytes != null ? 'Frame captured (${bytes.length ~/ 1024} KB)' : 'Capture unavailable',
                      Icons.camera_alt_rounded,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bedtime_outlined, color: AppTheme.electricVioletBright),
                  title: Text(
                    video.sleepTimerRemaining != null
                        ? 'Sleep Timer (${Formatters.durationFromDuration(video.sleepTimerRemaining!)})'
                        : 'Sleep Timer',
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openSleepTimerSheet();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded, color: AppTheme.electricVioletBright),
                  title: const Text('Video & Codec Info'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openCodecInfoSheet();
                  },
                ),
                const Divider(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    'WHEN PRESSING BACK',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: AppTheme.electricVioletBright),
                  ),
                ),
                for (final mode in VideoBackgroundMode.values)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      prefs.videoBackgroundMode == mode ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                      color: prefs.videoBackgroundMode == mode ? AppTheme.electricVioletBright : Colors.white54,
                    ),
                    title: Text(mode.label),
                    subtitle: Text(mode.description, style: const TextStyle(fontSize: 11.5)),
                    onTap: () {
                      ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(videoBackgroundMode: mode));
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final video = ref.watch(videoPlaybackProvider);
    final enhancement = ref.watch(videoEnhancementProvider);
    final gestures = ref.watch(gestureSettingsProvider);
    final ctrl = ref.read(videoPlaybackProvider.notifier);
    final videoController = ctrl.videoController;

    final maxMs = video.duration.inMilliseconds > 0 ? video.duration.inMilliseconds.toDouble() : 1.0;
    final posMs = video.position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _exitPlayer();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return Listener(
              onPointerDown: (_) {
                _activePointers++;
                if (_activePointers == 2 && gestures.twoFingerTapLock) {
                  ctrl.toggleLock();
                  _showHud(
                    video.isLocked ? 'Screen unlocked' : 'Screen locked',
                    video.isLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  );
                }
              },
              onPointerUp: (_) => _activePointers = (_activePointers - 1).clamp(0, 10),
              onPointerCancel: (_) => _activePointers = (_activePointers - 1).clamp(0, 10),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!gestures.singleTapToggleControls) return;
                  setState(() => _showControls = !_showControls);
                  if (_showControls) _scheduleHide();
                },
                onDoubleTapDown: (d) => _handleDoubleTap(d, size.width),
                onScaleStart: _onScaleStart,
                onScaleUpdate: (d) => _onScaleUpdate(d, size),
                onLongPressStart: (_) {
                  if (video.isLocked || !gestures.longPressDoubleSpeed) return;
                  _savedSpeedBeforeHold = video.speed;
                  _speedBoostActive = true;
                  ctrl.setSpeed(2.0);
                  _showHud('2x speed', Icons.speed_rounded);
                },
                onLongPressEnd: (_) {
                  if (_speedBoostActive) {
                    _speedBoostActive = false;
                    ctrl.setSpeed(_savedSpeedBeforeHold);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (video.audioOnlyMode)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: AppTheme.electricViolet.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.headphones_rounded, size: 42, color: AppTheme.electricVioletBright),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              video.current?.file.title ?? 'Background Audio',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            const Text('Control playback anytime from your status bar', style: TextStyle(color: Colors.white60, fontSize: 12.5)),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: ctrl.toggleAudioOnlyMode,
                              icon: const Icon(Icons.videocam_rounded, size: 18),
                              label: const Text('Show Video'),
                            ),
                          ],
                        ),
                      )
                    else
                      ColorFiltered(
                        colorFilter: ColorFilter.matrix(enhancement.toColorMatrix()),
                        child: Transform.scale(
                          scale: _zoomScale,
                          child: videoController != null
                              ? Video(
                                  controller: videoController,
                                  fit: _boxFitFor(video.aspectRatio),
                                  controls: NoVideoControls,
                                )
                              : const Center(
                                  child: CircularProgressIndicator(
                                    color: AppTheme.electricVioletBright,
                                  ),
                                ),
                        ),
                      ),

                    if (video.isBuffering)
                      const Center(child: CircularProgressIndicator(color: AppTheme.electricVioletBright)),

                    if (video.errorMessage != null)
                      Positioned(
                        top: 84,
                        left: 24,
                        right: 24,
                        child: Material(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              video.errorMessage!,
                              style: const TextStyle(color: AppTheme.warningAmber, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),

                    if (_hudLabel != null)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (_hudIsBoosted ? AppTheme.accent : Colors.white)
                                  .withValues(alpha: _hudIsBoosted ? 0.55 : 0.22),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_hudIcon != null)
                                Icon(
                                  _hudIcon,
                                  color: _hudIsBoosted ? AppTheme.accent : Colors.white,
                                  size: 28,
                                ),
                              const SizedBox(height: 6),
                              Text(
                                _hudLabel!,
                                style: TextStyle(
                                  color: _hudIsBoosted ? AppTheme.accent : Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              if (_hudProgress != null) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 132,
                                  height: 5,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        const ColoredBox(color: Colors.white24),
                                        FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: _hudProgress!.clamp(0.0, 1.0),
                                          child: ColoredBox(
                                            color: _hudIsBoosted ? AppTheme.accent : Colors.white,
                                          ),
                                        ),
                                        if (_hudIsBoosted)
                                          const Align(
                                            alignment: Alignment.center,
                                            child: SizedBox(
                                              width: 1.5,
                                              height: 5,
                                              child: ColoredBox(color: Colors.black87),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_hudIsBoosted) ...[
                                  const SizedBox(height: 4),
                                  const Text(
                                    'SOFT LIMITER ON · MAX 200%',
                                    style: TextStyle(
                                      color: Colors.white60,
                                      fontSize: 9.5,
                                      letterSpacing: 0.6,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),

                    if (video.isLocked && _showControls)
                      Center(
                        child: FilledButton.icon(
                          onPressed: ctrl.toggleLock,
                          icon: const Icon(Icons.lock_open_rounded),
                          label: const Text('Unlock Screen'),
                        ),
                      ),

                    if (_showControls && !video.isLocked) ...[
                      // Clean top bar
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(8, 30, 8, 16),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xE0000000), Colors.transparent],
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Back',
                                color: Colors.white,
                                icon: const Icon(Icons.arrow_back_rounded),
                                onPressed: _exitPlayer,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      video.current?.file.title ?? 'Video Player',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                    ),
                                    if (video.current != null)
                                      Text(
                                        '${video.current!.file.folderName} · ${video.current!.file.format.toUpperCase()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white60, fontSize: 11.5),
                                      ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: _openSoundSheet,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        video.isVolumeBoosted
                                            ? Icons.campaign_rounded
                                            : (video.volume < 1
                                                ? Icons.volume_off_rounded
                                                : Icons.volume_up_rounded),
                                        color: video.isVolumeBoosted ? AppTheme.accent : Colors.white,
                                        size: 20,
                                      ),
                                      if (video.isVolumeBoosted) ...[
                                        const SizedBox(width: 4),
                                        Text(
                                          '${video.volume.round()}%',
                                          style: const TextStyle(
                                            color: AppTheme.accent,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Enhance picture',
                                color: Colors.white,
                                icon: const Icon(Icons.auto_fix_high_rounded),
                                onPressed: () => showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (_) => const VideoEnhancementSheet(),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Audio & subtitles',
                                color: Colors.white,
                                icon: const Icon(Icons.subtitles_rounded),
                                onPressed: _openTracksSheet,
                              ),
                              IconButton(
                                tooltip: 'More options',
                                color: Colors.white,
                                icon: const Icon(Icons.more_vert_rounded),
                                onPressed: _openMoreSheet,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Clean centered transport controls
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              iconSize: 32,
                              color: Colors.white,
                              tooltip: 'Previous video',
                              icon: const Icon(Icons.skip_previous_rounded),
                              onPressed: ctrl.previous,
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              iconSize: 32,
                              color: Colors.white,
                              tooltip: 'Back 10s',
                              icon: const Icon(Icons.replay_10_rounded),
                              onPressed: () => ctrl.seekRelative(const Duration(seconds: -10)),
                            ),
                            const SizedBox(width: 14),
                            Container(
                              width: 66,
                              height: 66,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.accent,
                              ),
                              child: IconButton(
                                iconSize: 36,
                                color: Colors.white,
                                icon: Icon(video.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                                onPressed: ctrl.playOrPause,
                              ),
                            ),
                            const SizedBox(width: 14),
                            IconButton(
                              iconSize: 32,
                              color: Colors.white,
                              tooltip: 'Forward 10s',
                              icon: const Icon(Icons.forward_10_rounded),
                              onPressed: () => ctrl.seekRelative(const Duration(seconds: 10)),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              iconSize: 32,
                              color: Colors.white,
                              tooltip: 'Next video',
                              icon: const Icon(Icons.skip_next_rounded),
                              onPressed: ctrl.next,
                            ),
                          ],
                        ),
                      ),

                      // Clean bottom timeline + evenly spaced essentials
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SafeArea(
                          top: false,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [Color(0xE8000000), Colors.transparent],
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 50,
                                      child: Text(
                                        Formatters.durationFromDuration(
                                          Duration(milliseconds: (_scrubMs ?? posMs).clamp(0.0, maxMs).round()),
                                        ),
                                        style: TextStyle(
                                          color: _scrubMs != null ? AppTheme.accent : Colors.white,
                                          fontWeight: _scrubMs != null ? FontWeight.w700 : FontWeight.w500,
                                          fontSize: 12,
                                          fontFeatures: const [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3.5,
                                          activeTrackColor: AppTheme.accent,
                                          inactiveTrackColor: Colors.white24,
                                          thumbColor: AppTheme.accent,
                                          overlayColor: AppTheme.accent.withValues(alpha: 0.18),
                                          thumbShape: RoundSliderThumbShape(
                                            enabledThumbRadius: _scrubMs != null ? 8.0 : 6.0,
                                          ),
                                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
                                        ),
                                        child: Slider(
                                          value: (_scrubMs ?? posMs).clamp(0.0, maxMs),
                                          max: maxMs,
                                          onChangeStart: (v) {
                                            _autoHideTimer?.cancel();
                                            setState(() => _scrubMs = v);
                                          },
                                          onChanged: (v) {
                                            _autoHideTimer?.cancel();
                                            setState(() => _scrubMs = v);
                                          },
                                          onChangeEnd: (v) {
                                            final target = Duration(milliseconds: v.round());
                                            setState(() => _scrubMs = null);
                                            ctrl.seek(target);
                                            _scheduleHide();
                                          },
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 50,
                                      child: Text(
                                        Formatters.durationFromDuration(video.duration),
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          fontFeatures: [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(child: _bottomAction(Icons.lock_outline_rounded, 'Lock', ctrl.toggleLock)),
                                    Expanded(child: _bottomAction(Icons.speed_rounded, '${video.speed}x', _openSpeedSheet)),
                                    Expanded(
                                      child: _bottomAction(Icons.aspect_ratio_rounded, video.aspectRatio.label, () {
                                        final modes = AspectRatioMode.values;
                                        final next = modes[(modes.indexOf(video.aspectRatio) + 1) % modes.length];
                                        ctrl.setAspectRatio(next);
                                        _showHud('Aspect: ${next.label}', Icons.aspect_ratio_rounded);
                                      }),
                                    ),
                                    Expanded(
                                      child: _bottomAction(Icons.headphones_rounded, 'BG Audio', () {
                                        ctrl.toggleAudioOnlyMode();
                                        if (ref.read(videoPlaybackProvider).audioOnlyMode) {
                                          _showHud('Background audio active', Icons.headphones_rounded);
                                        }
                                      }),
                                    ),
                                    Expanded(child: _bottomAction(Icons.screen_rotation_rounded, _landscape ? 'Portrait' : 'Landscape', _toggleOrientation)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _bottomAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}
