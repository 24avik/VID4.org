import 'dart:io';

import 'package:material_ui/material_ui.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../widgets/audio_visualizer.dart';
import '../widgets/dynamic_island_sheet.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

/// Clean, calm minimal Now Playing audio screen (zero swirling halo rings or neon shadows).
class AudioPlayerScreen extends ConsumerStatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  ConsumerState<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends ConsumerState<AudioPlayerScreen> {
  bool _showLyrics = false;
  double? _scrubMs;
  int? _lastScrubTrackId;

  void _openQueueSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: Consumer(
          builder: (_, ref, _) {
            final audio = ref.watch(audioPlaybackProvider);
            final ctrl = ref.read(audioPlaybackProvider.notifier);
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Up Next (${audio.queue.length})',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: audio.queue.length,
                      itemBuilder: (_, idx) {
                        final item = audio.queue[idx];
                        final isCurrent = idx == audio.queueIndex;
                        return ListTile(
                          leading: isCurrent
                              ? SizedBox(
                                  width: 24,
                                  child: Center(
                                    child: MiniEqIndicator(isPlaying: audio.isPlaying, size: 16),
                                  ),
                                )
                              : const Icon(Icons.music_note_rounded),
                          title: Text(
                            item.file.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                              color: isCurrent ? AppTheme.accent : null,
                            ),
                          ),
                          subtitle: Text(item.metadata?.artist ?? item.file.folderName),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => ctrl.removeFromQueue(idx),
                          ),
                          onTap: () {
                            ctrl.playTrack(item, queue: audio.queue);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openSleepTimer() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Sleep Timer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              for (final mins in [0, 10, 15, 30, 45, 60])
                ListTile(
                  title: Text(mins == 0 ? 'Off' : '$mins minutes'),
                  onTap: () {
                    ref.read(audioPlaybackProvider.notifier).setSleepTimer(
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

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioPlaybackProvider);
    final dsp = ref.watch(audioDspProvider);
    final ctrl = ref.read(audioPlaybackProvider.notifier);
    final track = audio.current;
    final scheme = Theme.of(context).colorScheme;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Now Playing')),
        body: const Center(child: Text('Choose a track from Music to start playing.')),
      );
    }

    final maxMs = audio.duration.inMilliseconds > 0 ? audio.duration.inMilliseconds.toDouble() : 1.0;
    final posMs = audio.position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/music');
            }
          },
        ),
        title: Column(
          children: [
            Text(
              audio.isLoading ? 'LOADING' : (audio.isPlaying ? 'NOW PLAYING' : 'PAUSED'),
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.2,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              track.file.format.toUpperCase(),
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (Platform.isAndroid)
            IconButton(
              tooltip: 'Dynamic Island',
              icon: const Icon(Icons.picture_in_picture_alt_rounded, size: 20),
              onPressed: () => DynamicIslandSheet.show(context),
            ),
          IconButton(
            tooltip: 'Lyrics',
            icon: Icon(_showLyrics ? Icons.album_outlined : Icons.lyrics_outlined),
            onPressed: () => setState(() => _showLyrics = !_showLyrics),
          ),
          if (audio.isVolumeBoosted)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${audio.volume.round()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Sound & Equalizer',
            icon: const Icon(Icons.equalizer_rounded),
            onPressed: () => context.push('/equalizer'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final artSize = (constraints.maxHeight - 360).clamp(140.0, 300.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: (constraints.maxWidth - 48).clamp(0, double.infinity),
                  minHeight: (constraints.maxHeight - 36).clamp(0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (audio.errorMessage != null) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppTheme.accent, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(audio.errorMessage!, style: const TextStyle(fontSize: 12)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 16),
                                onPressed: ctrl.clearError,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: _showLyrics
                            ? SizedBox(height: artSize, child: _buildLyricsPanel(audio, scheme))
                            : Container(
                                width: artSize,
                                height: artSize,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: scheme.outline),
                                ),
                                child: MediaThumbnail(
                                  item: track,
                                  borderRadius: 17,
                                  showOverlays: false,
                                ),
                              ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),

              AudioVisualizer(bars: audio.visualizerBars, height: 34),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.file.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${track.metadata?.artist ?? "Unknown Artist"} · ${track.metadata?.album ?? track.file.folderName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (track.file.id > 0)
                    IconButton(
                      tooltip: track.isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
                      icon: Icon(
                        track.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: track.isFavorite ? AppTheme.accent : null,
                      ),
                      onPressed: () async {
                        final isFav = await ref.read(mediaRepositoryProvider).toggleFavorite(track.file.id);
                        ref.read(audioPlaybackProvider.notifier).setFavoriteForId(track.file.id, isFav);
                        ref.read(libraryRevisionProvider.notifier).bump();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              persist: false,
                              duration: const Duration(milliseconds: 1400),
                              content: Text(isFav ? 'Added to Favorites' : 'Removed from Favorites'),
                            ),
                          );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),

              Builder(
                builder: (_) {
                  final scrubbing = _scrubMs != null && _lastScrubTrackId == track.file.id;
                  final displayMs = (scrubbing ? _scrubMs! : posMs).clamp(0.0, maxMs);
                  final displayDuration = Duration(milliseconds: displayMs.round());
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3.5,
                          activeTrackColor: AppTheme.accent,
                          inactiveTrackColor: scheme.onSurface.withValues(alpha: 0.14),
                          thumbColor: AppTheme.accent,
                          overlayColor: AppTheme.accent.withValues(alpha: 0.16),
                          thumbShape: RoundSliderThumbShape(
                            enabledThumbRadius: scrubbing ? 8.0 : 6.0,
                            elevation: 1,
                          ),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                        ),
                        child: Slider(
                          value: displayMs,
                          max: maxMs,
                          onChangeStart: (v) {
                            setState(() {
                              _scrubMs = v;
                              _lastScrubTrackId = track.file.id;
                            });
                          },
                          onChanged: (v) {
                            setState(() {
                              _scrubMs = v;
                              _lastScrubTrackId = track.file.id;
                            });
                          },
                          onChangeEnd: (v) {
                            final target = Duration(milliseconds: v.round());
                            setState(() {
                              _scrubMs = null;
                              _lastScrubTrackId = null;
                            });
                            ctrl.seek(target);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Formatters.durationFromDuration(displayDuration),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: scrubbing ? FontWeight.w700 : FontWeight.w500,
                                color: scrubbing ? AppTheme.accent : scheme.onSurfaceVariant,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            Text(
                              Formatters.durationFromDuration(audio.duration),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.shuffle_rounded,
                      color: audio.shuffle ? AppTheme.accent : scheme.onSurfaceVariant,
                    ),
                    onPressed: ctrl.toggleShuffle,
                  ),
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.skip_previous_rounded),
                    onPressed: ctrl.previous,
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accent,
                    ),
                    child: IconButton(
                      iconSize: 32,
                      color: Colors.white,
                      icon: audio.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                            )
                          : Icon(audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      onPressed: ctrl.playOrPause,
                    ),
                  ),
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.skip_next_rounded),
                    onPressed: ctrl.next,
                  ),
                  IconButton(
                    icon: Icon(
                      audio.repeatMode == RepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                      color: audio.repeatMode != RepeatMode.off ? AppTheme.accent : scheme.onSurfaceVariant,
                    ),
                    onPressed: ctrl.cycleRepeatMode,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => context.push('/equalizer'),
                      icon: const Icon(Icons.equalizer_rounded, size: 16),
                      label: Text(
                        dsp.safeDirectAudio ? 'Bypass' : (dsp.enabled ? dsp.activePreset : 'Balanced'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _openSleepTimer,
                      icon: const Icon(Icons.bedtime_outlined, size: 16),
                      label: Text(
                        audio.sleepTimerRemaining != null
                            ? Formatters.durationFromDuration(audio.sleepTimerRemaining!)
                            : 'Timer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: _openQueueSheet,
                      icon: const Icon(Icons.queue_music_rounded, size: 16),
                      label: Text(
                        'Queue (${audio.queue.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLyricsPanel(ActiveAudioState audio, ColorScheme scheme) {
    if (audio.lyrics.isEmpty) {
      return Text(
        'No synchronized lyrics available for this track.',
        textAlign: TextAlign.center,
        style: TextStyle(color: scheme.onSurfaceVariant),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: audio.lyrics.length,
      itemBuilder: (_, idx) {
        final line = audio.lyrics[idx];
        final isActive = audio.position >= line.timestamp &&
            (idx == audio.lyrics.length - 1 || audio.position < audio.lyrics[idx + 1].timestamp);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            line.text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isActive ? 19 : 15,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color: isActive ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
