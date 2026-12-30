import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/delete_helper.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

enum CollectionKind { history, favorites, recentlyAdded, downloads }

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, required this.kind});
  final CollectionKind kind;

  String get _title => switch (kind) {
        CollectionKind.history => 'Playback History',
        CollectionKind.favorites => 'Favorites',
        CollectionKind.recentlyAdded => 'Recently Added',
        CollectionKind.downloads => 'Downloads',
      };

  Future<List<MediaItemView>> _load(WidgetRef ref) {
    final repo = ref.read(mediaRepositoryProvider);
    return switch (kind) {
      CollectionKind.history => repo.getHistory(),
      CollectionKind.favorites => repo.getFavorites(),
      CollectionKind.recentlyAdded => repo.getRecentlyAdded(limit: 50),
      CollectionKind.downloads => repo.getMedia(onlyDownloads: true),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(libraryRevisionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          if (kind == CollectionKind.history)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () async {
                await ref.read(mediaRepositoryProvider).clearHistory();
                ref.read(libraryRevisionProvider.notifier).bump();
              },
            ),
        ],
      ),
      body: FutureBuilder<List<MediaItemView>>(
        future: _load(ref),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
            return const MediaListShimmer(itemCount: 6);
          }
          final items = snap.data ?? const [];
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(
                    icon: Icons.video_collection_outlined,
                    color: AppTheme.electricVioletBright,
                    size: 54,
                    iconSize: 26,
                    radius: 16,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nothing in $_title yet.',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.paddingOf(context).bottom),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final item = items[idx];
              return Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                  leading: MediaThumbnail(
                    item: item,
                    width: item.isVideo ? 88 : 52,
                    height: 52,
                    borderRadius: 10,
                  ),
                  title: Text(item.file.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${item.file.format.toUpperCase()} · ${Formatters.fileSize(item.file.fileSize)} · ${item.file.folderName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: item.isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
                        icon: Icon(
                          item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: item.isFavorite ? AppTheme.accent : null,
                        ),
                        onPressed: () async {
                          final isFav = await ref.read(mediaRepositoryProvider).toggleFavorite(item.file.id);
                          if (item.isVideo) {
                            ref.read(videoPlaybackProvider.notifier).setFavoriteForId(item.file.id, isFav);
                          } else {
                            ref.read(audioPlaybackProvider.notifier).setFavoriteForId(item.file.id, isFav);
                          }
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
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete from Device',
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed, size: 20),
                        onPressed: () => DeleteMediaHelper.showDeleteSheet(context, ref, [item]),
                      ),
                    ],
                  ),
                  onTap: () {
                    if (item.isVideo) {
                      ref.read(videoPlaybackProvider.notifier).openMedia(item, queue: items);
                      context.push('/video-player');
                    } else {
                      ref.read(audioPlaybackProvider.notifier).playTrack(item, queue: items);
                      context.push('/audio-player');
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
