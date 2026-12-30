import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';

class DuplicatesScreen extends ConsumerWidget {
  const DuplicatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(libraryRevisionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Duplicate Candidates')),
      body: FutureBuilder<List<DuplicateGroup>>(
        future: ref.read(mediaRepositoryProvider).findDuplicates(),
        builder: (context, snap) {
          final groups = snap.data ?? const [];
          if (groups.isEmpty) {
            return Center(
              child: Text(
                'No duplicate media candidates detected.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final g = groups[idx];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.copy_all_rounded, size: 18, color: AppTheme.warningAmber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${g.items.length} candidates · ${g.reason}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final item in g.items)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.file.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${item.file.folderPath} · ${Formatters.fileSize(item.file.fileSize)}'),
                          trailing: IconButton(
                            tooltip: 'Remove from index',
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            onPressed: () async {
                              await ref.read(mediaRepositoryProvider).deleteMediaRows([item.file.id]);
                              ref.read(libraryRevisionProvider.notifier).bump();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
