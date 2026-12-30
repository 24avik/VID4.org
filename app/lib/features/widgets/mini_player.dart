import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import 'media_thumbnail.dart';
import 'ui_kit.dart';

/// Minimal flat docked mini-player bar matching the calm single-accent theme.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlaybackProvider);
    final video = ref.watch(videoPlaybackProvider);

    final showVideo = video.hasMedia && video.miniPlayerActive && !(video.current?.file.isPrivate ?? false);
    final showAudio = audio.hasTrack && !showVideo && !(audio.current?.file.isPrivate ?? false);
    if (!showVideo && !showAudio) return const SizedBox.shrink();

    final item = showVideo ? video.current! : audio.current!;
    final isPlaying = showVideo ? video.isPlaying : audio.isPlaying;
    final pos = showVideo ? video.position : audio.position;
    final dur = showVideo ? video.duration : audio.duration;
    final progress = dur.inMilliseconds > 0
        ? (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outline),
          ),
          child: InkWell(
            onTap: () {
              if (showVideo) {
                ref.read(videoPlaybackProvider.notifier).setMiniPlayerActive(false);
                context.push('/video-player');
              } else {
                context.push('/audio-player');
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 7, 6, 7),
                  child: Row(
                    children: [
                      MediaThumbnail(
                        item: item,
                        width: 42,
                        height: 42,
                        borderRadius: 8,
                        showOverlays: false,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.file.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                if (!showVideo) ...[
                                  MiniEqIndicator(isPlaying: isPlaying, size: 11),
                                  const SizedBox(width: 5),
                                ],
                                Expanded(
                                  child: Text(
                                    showVideo
                                        ? 'Video · ${item.file.format.toUpperCase()}'
                                        : (item.metadata?.artist ?? item.file.folderName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (!showVideo)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.skip_previous_rounded, size: 22),
                          onPressed: () => ref.read(audioPlaybackProvider.notifier).previous(),
                        ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        color: AppTheme.accent,
                        icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 24),
                        onPressed: () {
                          if (showVideo) {
                            ref.read(videoPlaybackProvider.notifier).playOrPause();
                          } else {
                            ref.read(audioPlaybackProvider.notifier).playOrPause();
                          }
                        },
                      ),
                      if (!showVideo)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.skip_next_rounded, size: 22),
                          onPressed: () => ref.read(audioPlaybackProvider.notifier).next(),
                        ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          if (showVideo) {
                            ref.read(videoPlaybackProvider.notifier).stopAndClose();
                          } else {
                            ref.read(audioPlaybackProvider.notifier).stop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 2,
                  backgroundColor: scheme.outlineVariant,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
