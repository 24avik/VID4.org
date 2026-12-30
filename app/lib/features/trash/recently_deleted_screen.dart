import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../state/app_providers.dart';
import '../widgets/ui_kit.dart';

/// Recently Deleted (Recycle Bin) screen holding real trashed files with Restore,
/// Restore All, Delete Permanently, and Empty Trash controls.
class RecentlyDeletedScreen extends ConsumerWidget {
  const RecentlyDeletedScreen({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref, DeletedItem item) async {
    final bridge = ref.read(nativeMediaBridgeProvider);
    final repo = ref.read(mediaRepositoryProvider);
    final restoredPath = await bridge.restoreFromTrash(
      trashPath: item.trashPath,
      originalUri: item.originalUri,
    );
    if (restoredPath == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(seconds: 3),
            content: Text('Could not restore file (missing or blocked by storage permission).'),
          ),
        );
      return;
    }
    await repo.restoreDeletedItemRecord(item, restoredPath);
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2400),
          content: Text('Restored "${item.title}" to ${item.folderName}'),
        ),
      );
  }

  Future<void> _deleteForever(BuildContext context, WidgetRef ref, DeletedItem item) async {
    final ok = await ref.read(nativeMediaBridgeProvider).deleteTrashFile(item.trashPath);
    if (ok) {
      await ref.read(mediaRepositoryProvider).removeDeletedItem(item.id);
      ref.read(libraryRevisionProvider.notifier).bump();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(milliseconds: 2400),
            content: Text('Permanently deleted "${item.title}"'),
          ),
        );
    }
  }

  Future<void> _emptyTrash(BuildContext context, WidgetRef ref, List<DeletedItem> items) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Empty Recently Deleted?'),
        content: Text('This permanently deletes ${items.length} file${items.length == 1 ? '' : 's'} from your device. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Empty All'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    for (final item in items) {
      await ref.read(nativeMediaBridgeProvider).deleteTrashFile(item.trashPath);
      await ref.read(mediaRepositoryProvider).removeDeletedItem(item.id);
    }
    ref.read(libraryRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deletedAsync = ref.watch(deletedItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Deleted'),
        actions: [
          deletedAsync.maybeWhen(
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () => _emptyTrash(context, ref, items),
                    child: const Text('Empty', style: TextStyle(color: AppTheme.dangerRed)),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: deletedAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IconBadge(
                      icon: Icons.delete_sweep_outlined,
                      color: AppTheme.electricVioletBright,
                      size: 56,
                      iconSize: 28,
                      radius: 16,
                    ),
                    const SizedBox(height: 14),
                    const Text('Recently Deleted is empty', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      'Deleted videos and songs appear here so you can undo or restore them before removing forever.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.paddingOf(context).bottom),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final item = items[idx];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  leading: IconBadge(
                    icon: item.mediaType == 'video' ? Icons.play_circle_outline_rounded : Icons.music_note_rounded,
                    color: AppTheme.dangerRed,
                  ),
                  title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${Formatters.fileSize(item.fileSize)} · Deleted ${Formatters.relativeTime(item.deletedAtMs)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Restore',
                        icon: Icon(Icons.restore_rounded, color: Theme.of(context).colorScheme.onSurface),
                        onPressed: () => _restore(context, ref, item),
                      ),
                      IconButton(
                        tooltip: 'Delete forever',
                        icon: const Icon(Icons.delete_forever_rounded, color: AppTheme.dangerRed),
                        onPressed: () => _deleteForever(context, ref, item),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const TrashListShimmer(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
