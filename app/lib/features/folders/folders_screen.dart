import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_providers.dart';
import '../widgets/ui_kit.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersProvider);
    final inaccessible = ref.watch(lastInaccessibleLocationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folders'),
        actions: [
          IconButton(
            tooltip: 'Add folder via SAF / Files',
            icon: const Icon(Icons.create_new_folder_outlined),
            onPressed: () async {
              final count = await ref.read(mediaScannerServiceProvider).pickAndScanFolder();
              ref.read(libraryRevisionProvider.notifier).bump();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    persist: false,
                    duration: const Duration(milliseconds: 2500),
                    content: Text('Indexed $count media file(s) from selected folder'),
                  ),
                );
            },
          ),
          IconButton(
            tooltip: 'Rescan all',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              await ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.paddingOf(context).bottom),
        children: [
          if (inaccessible.isNotEmpty) ...[
            Card(
              color: AppTheme.warningAmber.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppTheme.warningAmber.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.warningAmber),
                        SizedBox(width: 8),
                        Text('Restricted Locations', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final loc in inaccessible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• ${loc.location}: ${loc.reason}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          foldersAsync.when(
            data: (folders) {
              if (folders.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      const Icon(Icons.folder_off_outlined, size: 44, color: AppTheme.electricVioletBright),
                      const SizedBox(height: 12),
                      const Text('No folders indexed yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(
                        'Tap the folder icon above to select a directory via Storage Access Framework / Files.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  for (final f in folders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: f.isHidden || f.isExcluded
                                  ? Theme.of(context).colorScheme.surfaceContainer
                                  : AppTheme.electricViolet.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              f.isHidden ? Icons.visibility_off_rounded : Icons.folder_rounded,
                              color: f.isHidden ? Colors.grey : AppTheme.electricVioletBright,
                            ),
                          ),
                          title: Text(f.folderName, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${f.videoCount} video · ${f.audioCount} audio · ${Formatters.fileSize(f.totalSizeBytes)}'
                            '${f.isHidden ? ' · Hidden' : ''}'
                            '${f.isExcluded ? ' · Excluded' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) async {
                              final repo = ref.read(mediaRepositoryProvider);
                              if (action == 'rescan') {
                                await ref.read(mediaScannerServiceProvider).rescanFolder(f.folderPath);
                              } else if (action == 'hide') {
                                await repo.setFolderHidden(f.folderPath, hidden: !f.isHidden, reason: 'hidden');
                              } else if (action == 'exclude') {
                                await repo.setFolderHidden(f.folderPath, hidden: !f.isExcluded, reason: 'excluded');
                              }
                              ref.read(libraryRevisionProvider.notifier).bump();
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'rescan', child: Text('Rescan folder')),
                              PopupMenuItem(
                                value: 'hide',
                                child: Text(f.isHidden ? 'Unhide folder' : 'Hide folder'),
                              ),
                              PopupMenuItem(
                                value: 'exclude',
                                child: Text(f.isExcluded ? 'Include in library' : 'Exclude from library'),
                              ),
                            ],
                          ),
                          onTap: () {
                            final encodedPath = Uri.encodeComponent(f.folderPath);
                            final encodedTitle = Uri.encodeComponent(f.folderName);
                            context.push('/folder?path=$encodedPath&title=$encodedTitle');
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
            loading: () => const FolderListShimmer(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
