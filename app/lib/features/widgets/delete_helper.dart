import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';
import 'ui_kit.dart';

/// Real device delete sheet with two honest options:
/// 1) Move to Recently Deleted (removes real file from public folders & library, supports instant Undo & Restore)
/// 2) Delete Permanently (permanently deletes actual file bytes from device storage)
class DeleteMediaHelper {
  static Future<bool> showDeleteSheet(
    BuildContext context,
    WidgetRef ref,
    List<MediaItemView> items,
  ) async {
    if (items.isEmpty) return false;
    final totalBytes = items.fold<int>(0, (s, i) => s + i.file.fileSize);
    final label = items.length == 1
        ? '"${items.first.file.title}"'
        : '${items.length} files (${Formatters.fileSize(totalBytes)})';

    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: IconBadge(
                  icon: Icons.delete_outline_rounded,
                  color: AppTheme.dangerRed,
                  size: 54,
                  iconSize: 26,
                  radius: 16,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Delete $label?',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Files are removed from your device storage, not just from Vid4.org.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.electricViolet),
                onPressed: () => Navigator.pop(ctx, 'trash'),
                icon: const Icon(Icons.restore_from_trash_rounded, size: 19),
                label: const Text('Move to Recently Deleted'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.dangerRed,
                  side: BorderSide(color: AppTheme.dangerRed.withValues(alpha: 0.45)),
                ),
                onPressed: () => Navigator.pop(ctx, 'permanent'),
                icon: const Icon(Icons.delete_forever_rounded, size: 19),
                label: const Text('Delete Permanently from Device'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );

    if (choice == null || !context.mounted) return false;
    if (choice == 'trash') {
      return _moveToTrashWithUndo(context, ref, items);
    }
    return _deletePermanently(context, ref, items);
  }

  static Future<bool> _moveToTrashWithUndo(
    BuildContext context,
    WidgetRef ref,
    List<MediaItemView> items,
  ) async {
    final bridge = ref.read(nativeMediaBridgeProvider);
    final repo = ref.read(mediaRepositoryProvider);

    final payload = items
        .map((i) => {
              'externalId': i.file.externalId,
              'uri': i.file.uri,
              'contentUri': i.file.contentUri,
              'fileName': i.file.fileName,
            })
        .toList();

    final res = await bridge.moveToTrash(payload);
    final trashedRecords = <DeletedItem>[];

    for (final i in items) {
      final tPath = res.trashedPathsByExternalId[i.file.externalId];
      if (tPath != null) {
        final rec = await repo.recordDeletedItem(file: i.file, trashPath: tPath);
        trashedRecords.add(rec);
      }
    }

    // Fallback: if scoped storage required system confirmation dialog for remaining URIs.
    if (res.needsSystemDeleteUris.isNotEmpty) {
      final confirmed = await bridge.requestSystemDelete(res.needsSystemDeleteUris);
      if (confirmed) {
        final ids = items
            .where((i) =>
                res.needsSystemDeleteUris.contains(i.file.contentUri) ||
                res.needsSystemDeleteUris.contains(i.file.uri))
            .map((i) => i.file.id)
            .toList();
        await repo.deleteMediaRows(ids);
      }
    }

    ref.read(libraryRevisionProvider.notifier).bump();
    if (!context.mounted) return trashedRecords.isNotEmpty;

    if (trashedRecords.isEmpty && res.needsSystemDeleteUris.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(seconds: 3),
            content: Text('Could not delete from device. Enable All Files Access in Settings and retry.'),
          ),
        );
      return false;
    }

    if (trashedRecords.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 4),
            dismissDirection: DismissDirection.horizontal,
            content: Text(
              'Moved ${trashedRecords.length} file${trashedRecords.length == 1 ? '' : 's'} to Recently Deleted',
            ),
            action: SnackBarAction(
              label: 'Undo',
              textColor: AppTheme.accent,
              onPressed: () async {
                for (final rec in trashedRecords) {
                  final restored = await bridge.restoreFromTrash(
                    trashPath: rec.trashPath,
                    originalUri: rec.originalUri,
                  );
                  if (restored != null) {
                    await repo.restoreDeletedItemRecord(rec, restored);
                  }
                }
                ref.read(libraryRevisionProvider.notifier).bump();
              },
            ),
          ),
        );
    }
    return true;
  }

  static Future<bool> _deletePermanently(
    BuildContext context,
    WidgetRef ref,
    List<MediaItemView> items,
  ) async {
    final bridge = ref.read(nativeMediaBridgeProvider);
    final repo = ref.read(mediaRepositoryProvider);

    final payload = items
        .map((i) => {
              'key': i.file.externalId,
              'externalId': i.file.externalId,
              'uri': i.file.uri,
              'contentUri': i.file.contentUri,
              'fileSize': i.file.fileSize,
            })
        .toList();

    final res = await bridge.deletePermanently(payload);
    final deletedExtIds = List<String>.from(res.deletedIds);
    var freed = res.bytesFreed;

    if (res.needsSystemDeleteUris.isNotEmpty) {
      final approved = await bridge.requestSystemDelete(res.needsSystemDeleteUris);
      if (approved) {
        for (final i in items) {
          if (res.needsSystemDeleteUris.contains(i.file.contentUri) ||
              res.needsSystemDeleteUris.contains(i.file.uri)) {
            deletedExtIds.add(i.file.externalId);
            freed += i.file.fileSize;
          }
        }
      }
    }

    await repo.deleteMediaByExternalIds(deletedExtIds);
    ref.read(libraryRevisionProvider.notifier).bump();

    if (!context.mounted) return deletedExtIds.isNotEmpty;
    if (deletedExtIds.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(seconds: 3),
            content: Text('Delete was cancelled or blocked by storage permissions.'),
          ),
        );
      return false;
    }

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2800),
          content: Text(
            'Deleted ${deletedExtIds.length} file${deletedExtIds.length == 1 ? '' : 's'} from device'
            '${freed > 0 ? ' · Freed ${Formatters.fileSize(freed)}' : ''}',
          ),
        ),
      );
    return true;
  }
}
