import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_providers.dart';
import '../widgets/ui_kit.dart';

/// Clean, minimal Library menu using uniform monochrome icon tiles and one accent color.
class LibraryHubScreen extends ConsumerWidget {
  const LibraryHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(mediaStatsProvider).value;
    final foldersCount = ref.watch(foldersProvider).value?.length ?? 0;
    final deletedCount = ref.watch(deletedItemsProvider).value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const MediaFlowAppBarTitle(title: 'Library'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const _SectionLabel('COLLECTIONS'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.folder_outlined,
                  title: 'Folders',
                  subtitle: 'Browse storage directories',
                  count: '$foldersCount',
                  onTap: () => context.push('/folders'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.queue_music_rounded,
                  title: 'Playlists',
                  subtitle: 'Custom video & audio lists',
                  count: '${stats?.playlistCount ?? 0}',
                  onTap: () => context.push('/playlists'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favorites',
                  subtitle: 'Saved videos and tracks',
                  count: '${stats?.favoriteCount ?? 0}',
                  onTap: () => context.push('/favorites'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.history_rounded,
                  title: 'History',
                  subtitle: 'Recently played media',
                  onTap: () => context.push('/history'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.download_done_rounded,
                  title: 'Downloads',
                  subtitle: 'Media from Download folders',
                  onTap: () => context.push('/downloads'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const _SectionLabel('PRIVACY & TOOLS'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Private Folder',
                  subtitle: 'PIN-locked hidden media',
                  onTap: () => context.push('/private'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.cleaning_services_outlined,
                  title: 'Storage Cleanup',
                  subtitle: 'Junk, duplicates & corrupted files',
                  onTap: () => context.push('/cleanup'),
                ),
                const Divider(height: 1, indent: 66),
                _MenuRow(
                  icon: Icons.delete_outline_rounded,
                  title: 'Recently Deleted',
                  subtitle: 'Restore or permanently delete',
                  count: deletedCount > 0 ? '$deletedCount' : null,
                  onTap: () => context.push('/trash'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const _SectionLabel('SOUND'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: _MenuRow(
              icon: Icons.equalizer_rounded,
              title: 'Equalizer & Sound',
              subtitle: '10/20-band EQ, presets & bass boost',
              onTap: () => context.push('/equalizer'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.9,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: IconBadge(icon: icon, size: 38, iconSize: 19, radius: 10),
      title: Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: muted)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count != null) ...[
            Text(
              count!,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.accent),
            ),
            const SizedBox(width: 6),
          ],
          Icon(Icons.chevron_right_rounded, size: 20, color: muted),
        ],
      ),
      onTap: onTap,
    );
  }
}
