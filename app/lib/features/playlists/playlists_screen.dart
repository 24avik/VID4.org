import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

enum _PlaylistSort { recent, name, items }

class PlaylistsScreen extends ConsumerStatefulWidget {
  const PlaylistsScreen({super.key});

  @override
  ConsumerState<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends ConsumerState<PlaylistsScreen> {
  static const _quickStarters = ['Watch Later', 'Favorites Mix', 'Music Queue', 'Travel'];

  bool _searchOpen = false;
  String _search = '';
  _PlaylistSort _sort = _PlaylistSort.recent;

  Future<void> _openCreateDialog({String? initialName}) async {
    final result = await showDialog<_PlaylistFormResult>(
      context: context,
      builder: (_) => _PlaylistFormDialog(
        title: 'New Playlist',
        submitLabel: 'Create',
        initialName: initialName ?? '',
      ),
    );
    if (result == null || !mounted) return;
    final created = await ref.read(mediaRepositoryProvider).createPlaylist(
          result.name,
          description: result.description,
        );
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 3),
          content: Text('Created "${created.name}"'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => _openDetail(created.id),
          ),
        ),
      );
  }

  Future<void> _createQuickStarter(String name) async {
    final created = await ref.read(mediaRepositoryProvider).createPlaylist(name);
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    _openDetail(created.id);
  }

  Future<void> _openRenameDialog(PlaylistSummary summary) async {
    final result = await showDialog<_PlaylistFormResult>(
      context: context,
      builder: (_) => _PlaylistFormDialog(
        title: 'Edit Playlist',
        submitLabel: 'Save',
        initialName: summary.playlist.name,
        initialDescription: summary.playlist.description,
      ),
    );
    if (result == null || !mounted) return;
    await ref.read(mediaRepositoryProvider).updatePlaylist(
          summary.playlist.id,
          name: result.name,
          description: result.description,
        );
    ref.read(libraryRevisionProvider.notifier).bump();
  }

  Future<bool> _confirmAndDelete(
    PlaylistSummary summary, {
    required ScaffoldMessengerState messenger,
  }) async {
    final count = summary.itemCount;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${summary.playlist.name}"?'),
        content: Text(
          count == 0
              ? 'This removes the empty playlist. Your media files stay untouched.'
              : 'This removes the playlist ($count item${count == 1 ? '' : 's'}). Your media files stay untouched.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    final savedName = summary.playlist.name;
    final savedDesc = summary.playlist.description;
    final savedIds = summary.items.map((e) => e.file.id).toList();
    final repo = ref.read(mediaRepositoryProvider);
    final revision = ref.read(libraryRevisionProvider.notifier);

    await repo.deletePlaylist(summary.playlist.id);
    revision.bump();

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 4),
          content: Text('Deleted "$savedName"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await repo.createPlaylist(savedName, description: savedDesc);
              if (savedIds.isNotEmpty) {
                await repo.addItemsToPlaylist(restored.id, savedIds);
              }
              revision.bump();
            },
          ),
        ),
      );
    return true;
  }

  Future<void> _exportJson(List<PlaylistSummary> list) async {
    if (list.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2400),
            content: Text('Create a playlist before exporting'),
          ),
        );
      return;
    }
    final jsonStr = await ref.read(backupServiceProvider).exportJsonString();
    await SharePlus.instance.share(ShareParams(text: jsonStr, subject: 'Vid4.org Backup'));
  }

  void _openDetail(int playlistId) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => _PlaylistDetailScreen(playlistId: playlistId),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final enter = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final fadeIn = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
          );
          final exitShift = Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.045, 0),
          ).animate(CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic));
          return SlideTransition(
            position: exitShift,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0.10, 0), end: Offset.zero).animate(enter),
              child: FadeTransition(opacity: fadeIn, child: child),
            ),
          );
        },
      ),
    );
  }

  void _playPlaylist(PlaylistSummary summary, {bool shuffle = false}) {
    if (summary.items.isEmpty) {
      _openDetail(summary.playlist.id);
      return;
    }
    _playQueue(context, ref, summary.items, shuffle: shuffle);
  }

  List<PlaylistSummary> _filterAndSort(List<PlaylistSummary> source) {
    final q = _search.trim().toLowerCase();
    var list = q.isEmpty
        ? List<PlaylistSummary>.from(source)
        : source
            .where((p) =>
                p.playlist.name.toLowerCase().contains(q) ||
                p.playlist.description.toLowerCase().contains(q))
            .toList();

    switch (_sort) {
      case _PlaylistSort.recent:
        list.sort((a, b) => b.playlist.updatedAtMs.compareTo(a.playlist.updatedAtMs));
      case _PlaylistSort.name:
        list.sort((a, b) => a.playlist.name.toLowerCase().compareTo(b.playlist.name.toLowerCase()));
      case _PlaylistSort.items:
        list.sort((a, b) => b.itemCount.compareTo(a.itemCount));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final playlistsAsync = ref.watch(playlistsProvider);
    final raw = playlistsAsync.value ?? const <PlaylistSummary>[];
    final hasAny = raw.isNotEmpty;
    final filtered = _filterAndSort(raw);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: _searchOpen
            ? TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(
                  hintText: 'Search playlists...',
                  border: InputBorder.none,
                ),
              )
            : const Text('Playlists'),
        actions: [
          if (hasAny)
            IconButton(
              tooltip: _searchOpen ? 'Close search' : 'Search playlists',
              icon: Icon(_searchOpen ? Icons.close_rounded : Icons.search_rounded),
              onPressed: () => setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) _search = '';
              }),
            ),
          if (hasAny)
            PopupMenuButton<_PlaylistSort>(
              tooltip: 'Sort playlists',
              icon: const Icon(Icons.sort_rounded),
              initialValue: _sort,
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _PlaylistSort.recent, child: Text('Recently updated')),
                PopupMenuItem(value: _PlaylistSort.name, child: Text('Name (A–Z)')),
                PopupMenuItem(value: _PlaylistSort.items, child: Text('Most items')),
              ],
            ),
          if (hasAny)
            IconButton(
              tooltip: 'Export JSON backup',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => _exportJson(raw),
            ),
        ],
      ),
      floatingActionButton: hasAny
          ? FloatingActionButton.extended(
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              onPressed: _openCreateDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Playlist'),
            )
          : null,
      body: playlistsAsync.when(
        loading: () => const _PlaylistsSkeleton(),
        error: (e, _) => _CenteredMessage(
          icon: Icons.error_outline_rounded,
          title: 'Could not load playlists',
          subtitle: 'Try refreshing your library to view saved lists.',
          primaryLabel: 'Retry',
          onPrimary: () => ref.invalidate(playlistsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return _EmptyPlaylistsView(
              quickStarters: _quickStarters,
              onCreateTap: _openCreateDialog,
              onQuickStarterTap: _createQuickStarter,
            );
          }

          if (filtered.isEmpty) {
            return _CenteredMessage(
              icon: Icons.search_off_rounded,
              title: 'No matching playlists',
              subtitle: 'Nothing matched "${_search.trim()}".',
              primaryLabel: 'Clear Search',
              onPrimary: () => setState(() {
                _search = '';
                _searchOpen = false;
              }),
            );
          }

          final totalItems = list.fold<int>(0, (sum, p) => sum + p.itemCount);
          final totalDurationMs = list.fold<int>(
            0,
            (sum, p) => sum + p.items.fold<int>(0, (s, i) => s + i.file.durationMs),
          );

          return ListView(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 96 + MediaQuery.paddingOf(context).bottom),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 2, right: 2, bottom: 12),
                child: Text(
                  '${list.length} playlist${list.length == 1 ? '' : 's'}'
                  ' · $totalItems item${totalItems == 1 ? '' : 's'}'
                  '${totalDurationMs > 0 ? ' · ${Formatters.duration(totalDurationMs)}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                ),
              ),
              for (var i = 0; i < filtered.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _PlaylistCard(
                  summary: filtered[i],
                  onTap: () => _openDetail(filtered[i].playlist.id),
                  onPlay: () => _playPlaylist(filtered[i]),
                  onShuffle: () => _playPlaylist(filtered[i], shuffle: true),
                  onAddMedia: () => _openAddMediaSheet(context, filtered[i]),
                  onRename: () => _openRenameDialog(filtered[i]),
                  onDelete: () => _confirmAndDelete(
                    filtered[i],
                    messenger: ScaffoldMessenger.of(context),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

void _playQueue(
  BuildContext context,
  WidgetRef ref,
  List<MediaItemView> items, {
  MediaItemView? startItem,
  bool shuffle = false,
}) {
  if (items.isEmpty) return;
  final first = startItem ?? (shuffle ? items[math.Random().nextInt(items.length)] : items.first);
  // Keep playback queue scoped to compatible media type so video/audio players never mismatch.
  var compatible = items.where((e) => e.isVideo == first.isVideo).toList();
  if (compatible.isEmpty) compatible = [first];
  if (shuffle) {
    compatible = List<MediaItemView>.from(compatible)..shuffle(math.Random());
  }
  final target = shuffle ? compatible.first : first;
  if (target.isVideo) {
    ref.read(videoPlaybackProvider.notifier).openMedia(target, queue: compatible);
    context.push('/video-player');
  } else {
    ref.read(audioPlaybackProvider.notifier).playTrack(target, queue: compatible);
    context.push('/audio-player');
  }
}

Future<void> _openAddMediaSheet(
  BuildContext context,
  PlaylistSummary summary, {
  int initialTab = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AddMediaPickerSheet(
      playlistId: summary.playlist.id,
      playlistName: summary.playlist.name,
      existingIds: summary.items.map((e) => e.file.id).toSet(),
      initialTab: initialTab,
    ),
  );
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.summary,
    required this.onTap,
    required this.onPlay,
    required this.onShuffle,
    required this.onAddMedia,
    required this.onRename,
    required this.onDelete,
  });

  final PlaylistSummary summary;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback onShuffle;
  final VoidCallback onAddMedia;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalDurMs = summary.items.fold<int>(0, (s, i) => s + i.file.durationMs);
    final isEmpty = summary.items.isEmpty;
    final metaLine = isEmpty
        ? 'Empty · Tap to add media'
        : '${summary.itemCount} item${summary.itemCount == 1 ? '' : 's'}'
            '${totalDurMs > 0 ? ' · ${Formatters.duration(totalDurMs)}' : ''}';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.7), width: 0.7),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Row(
            children: [
              _PlaylistCover(items: summary.items, size: 58, radius: 10),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      summary.playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      metaLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.2, color: scheme.onSurfaceVariant),
                    ),
                    if (summary.playlist.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        summary.playlist.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isEmpty)
                IconButton(
                  tooltip: 'Play all',
                  visualDensity: VisualDensity.compact,
                  onPressed: onPlay,
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                ),
              PopupMenuButton<String>(
                tooltip: 'Playlist options',
                icon: Icon(Icons.more_vert_rounded, size: 20, color: scheme.onSurfaceVariant),
                onSelected: (value) {
                  switch (value) {
                    case 'play':
                      onPlay();
                    case 'shuffle':
                      onShuffle();
                    case 'add':
                      onAddMedia();
                    case 'rename':
                      onRename();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  if (!isEmpty) ...[
                    const PopupMenuItem(value: 'play', child: Text('Play all')),
                    const PopupMenuItem(value: 'shuffle', child: Text('Shuffle play')),
                  ],
                  const PopupMenuItem(value: 'add', child: Text('Add media')),
                  const PopupMenuItem(value: 'rename', child: Text('Rename / edit')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppTheme.accent)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistCover extends StatelessWidget {
  const _PlaylistCover({
    required this.items,
    required this.size,
    required this.radius,
  });

  final List<MediaItemView> items;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.65), width: 0.7),
        ),
        child: Icon(
          Icons.queue_music_rounded,
          size: size * 0.44,
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    if (items.length < 4) {
      return MediaThumbnail(
        item: items.first,
        width: size,
        height: size,
        borderRadius: radius,
        showOverlays: false,
      );
    }
    final half = (size - 2) / 2;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: Column(
          children: [
            Row(
              children: [
                MediaThumbnail(item: items[0], width: half, height: half, borderRadius: 0, showOverlays: false),
                const SizedBox(width: 2),
                MediaThumbnail(item: items[1], width: half, height: half, borderRadius: 0, showOverlays: false),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                MediaThumbnail(item: items[2], width: half, height: half, borderRadius: 0, showOverlays: false),
                const SizedBox(width: 2),
                MediaThumbnail(item: items[3], width: half, height: half, borderRadius: 0, showOverlays: false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPlaylistsView extends StatelessWidget {
  const _EmptyPlaylistsView({
    required this.quickStarters,
    required this.onCreateTap,
    required this.onQuickStarterTap,
  });

  final List<String> quickStarters;
  final VoidCallback onCreateTap;
  final ValueChanged<String> onQuickStarterTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: scheme.outline.withValues(alpha: 0.75), width: 0.8),
                ),
                child: Icon(Icons.queue_music_rounded, size: 32, color: scheme.onSurface),
              ),
              const SizedBox(height: 18),
              const Text(
                'No playlists yet',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
              ),
              const SizedBox(height: 8),
              Text(
                'Group videos and music into custom queues for offline playback.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.4, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(188, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onCreateTap,
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Create Playlist'),
              ),
              const SizedBox(height: 26),
              Text(
                'QUICK START',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.9,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final name in quickStarters)
                    ActionChip(
                      label: Text(name, style: const TextStyle(fontSize: 12.5)),
                      avatar: const Icon(Icons.add_rounded, size: 15),
                      onPressed: () => onQuickStarterTap(name),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon: icon, size: 56, iconSize: 26, radius: 16),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onPrimary,
              child: Text(primaryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistsSkeleton extends StatelessWidget {
  const _PlaylistsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const Row(
          children: [
            ShimmerBox(width: 68, height: 68, radius: 14),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 156, height: 14, radius: 6),
                  SizedBox(height: 8),
                  ShimmerBox(width: 96, height: 10, radius: 5),
                ],
              ),
            ),
            SizedBox(width: 12),
            ShimmerBox(width: 28, height: 28, radius: 14),
          ],
        ),
      ),
    );
  }
}

class _PlaylistDetailScreen extends ConsumerStatefulWidget {
  const _PlaylistDetailScreen({required this.playlistId});

  final int playlistId;

  @override
  ConsumerState<_PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends ConsumerState<_PlaylistDetailScreen> {
  bool _searchOpen = false;
  String _search = '';

  Future<void> _rename(PlaylistSummary summary) async {
    final result = await showDialog<_PlaylistFormResult>(
      context: context,
      builder: (_) => _PlaylistFormDialog(
        title: 'Edit Playlist',
        submitLabel: 'Save',
        initialName: summary.playlist.name,
        initialDescription: summary.playlist.description,
      ),
    );
    if (result == null || !mounted) return;
    await ref.read(mediaRepositoryProvider).updatePlaylist(
          summary.playlist.id,
          name: result.name,
          description: result.description,
        );
    ref.read(libraryRevisionProvider.notifier).bump();
  }

  Future<void> _deleteAndClose(PlaylistSummary summary) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${summary.playlist.name}"?'),
        content: Text(
          summary.itemCount == 0
              ? 'This removes the empty playlist. Your media files stay untouched.'
              : 'This removes the playlist (${summary.itemCount} item${summary.itemCount == 1 ? '' : 's'}). Your media files stay untouched.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final savedName = summary.playlist.name;
    final savedDesc = summary.playlist.description;
    final savedIds = summary.items.map((e) => e.file.id).toList();
    final repo = ref.read(mediaRepositoryProvider);
    final revision = ref.read(libraryRevisionProvider.notifier);

    await repo.deletePlaylist(summary.playlist.id);
    revision.bump();
    if (mounted) Navigator.of(context).pop();

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 4),
          content: Text('Deleted "$savedName"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await repo.createPlaylist(savedName, description: savedDesc);
              if (savedIds.isNotEmpty) {
                await repo.addItemsToPlaylist(restored.id, savedIds);
              }
              revision.bump();
            },
          ),
        ),
      );
  }

  Future<void> _removeWithUndo(PlaylistSummary summary, MediaItemView item, int index) async {
    final repo = ref.read(mediaRepositoryProvider);
    final revision = ref.read(libraryRevisionProvider.notifier);
    final orderedBefore = summary.items.map((e) => e.file.id).toList();
    await repo.removeItemFromPlaylist(summary.playlist.id, item.file.id);
    revision.bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 4),
          content: Text('Removed "${item.file.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await repo.addItemsToPlaylist(summary.playlist.id, [item.file.id]);
              final validOrder = orderedBefore.toList();
              if (!validOrder.contains(item.file.id)) {
                validOrder.insert(index.clamp(0, validOrder.length), item.file.id);
              }
              await repo.reorderPlaylistItems(summary.playlist.id, validOrder);
              revision.bump();
            },
          ),
        ),
      );
  }

  Future<void> _onReorder(PlaylistSummary summary, int oldIdx, int newIdx) async {
    if (oldIdx == newIdx) return;
    final ids = summary.items.map((e) => e.file.id).toList();
    final moved = ids.removeAt(oldIdx);
    ids.insert(newIdx, moved);
    await ref.read(mediaRepositoryProvider).reorderPlaylistItems(summary.playlist.id, ids);
    ref.read(libraryRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context) {
    final playlistsAsync = ref.watch(playlistsProvider);
    final scheme = Theme.of(context).colorScheme;

    final summary = playlistsAsync.value
        ?.where((p) => p.playlist.id == widget.playlistId)
        .firstOrNull;

    if ((playlistsAsync.isLoading || playlistsAsync.isRefreshing) && summary == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const _PlaylistsSkeleton(),
      );
    }

    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: _CenteredMessage(
          icon: Icons.queue_music_rounded,
          title: 'Playlist unavailable',
          subtitle: 'This playlist may have been deleted.',
          primaryLabel: 'Go Back',
          onPrimary: () => Navigator.of(context).pop(),
        ),
      );
    }

    final q = _search.trim().toLowerCase();
    final displayed = q.isEmpty
        ? summary.items
        : summary.items
            .where((i) =>
                i.file.title.toLowerCase().contains(q) ||
                i.file.folderName.toLowerCase().contains(q) ||
                (i.metadata?.artist ?? '').toLowerCase().contains(q))
            .toList();

    final videoCount = summary.items.where((i) => i.isVideo).length;
    final audioCount = summary.items.length - videoCount;
    final totalDurMs = summary.items.fold<int>(0, (s, i) => s + i.file.durationMs);
    final statsParts = <String>[
      if (videoCount > 0) '$videoCount video${videoCount == 1 ? '' : 's'}',
      if (audioCount > 0) '$audioCount track${audioCount == 1 ? '' : 's'}',
      if (totalDurMs > 0) Formatters.duration(totalDurMs),
    ];

    return Scaffold(
      appBar: AppBar(
        title: _searchOpen
            ? TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(
                  hintText: 'Search in playlist...',
                  border: InputBorder.none,
                ),
              )
            : Text(summary.playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (summary.items.length >= 5)
            IconButton(
              tooltip: _searchOpen ? 'Close search' : 'Search items',
              icon: Icon(_searchOpen ? Icons.close_rounded : Icons.search_rounded),
              onPressed: () => setState(() {
                _searchOpen = !_searchOpen;
                if (!_searchOpen) _search = '';
              }),
            ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (v) {
              switch (v) {
                case 'add':
                  _openAddMediaSheet(context, summary);
                case 'rename':
                  _rename(summary);
                case 'shuffle':
                  _playQueue(context, ref, summary.items, shuffle: true);
                case 'delete':
                  _deleteAndClose(summary);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'add', child: Text('Add media')),
              if (summary.items.length >= 2)
                const PopupMenuItem(value: 'shuffle', child: Text('Shuffle play')),
              const PopupMenuItem(value: 'rename', child: Text('Rename / edit')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete playlist', style: TextStyle(color: AppTheme.accent)),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Compact playlist header card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _PlaylistCover(items: summary.items, size: 78, radius: 12),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.playlist.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            statsParts.isEmpty ? 'No media yet' : statsParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                          ),
                          if (summary.playlist.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              summary.playlist.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (summary.items.isNotEmpty) ...[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _playQueue(context, ref, summary.items),
                        icon: const Icon(Icons.play_arrow_rounded, size: 19),
                        label: const Text('Play All'),
                      ),
                      if (summary.items.length >= 2)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => _playQueue(context, ref, summary.items, shuffle: true),
                          icon: const Icon(Icons.shuffle_rounded, size: 17),
                          label: const Text('Shuffle'),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openAddMediaSheet(context, summary),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ] else ...[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openAddMediaSheet(context, summary),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text('Add Media'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outline.withValues(alpha: 0.6)),

          Expanded(
            child: summary.items.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconBadge(
                            icon: Icons.playlist_add_rounded,
                            size: 58,
                            iconSize: 28,
                            radius: 16,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'This playlist is empty',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add videos or audio tracks stored on your device.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _openAddMediaSheet(context, summary, initialTab: 1),
                                icon: const Icon(Icons.movie_outlined, size: 17),
                                label: const Text('Pick Videos'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _openAddMediaSheet(context, summary, initialTab: 2),
                                icon: const Icon(Icons.music_note_rounded, size: 17),
                                label: const Text('Pick Music'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : displayed.isEmpty
                    ? _CenteredMessage(
                        icon: Icons.search_off_rounded,
                        title: 'No matching items',
                        subtitle: 'Nothing matched "${_search.trim()}".',
                        primaryLabel: 'Clear Search',
                        onPrimary: () => setState(() {
                          _search = '';
                          _searchOpen = false;
                        }),
                      )
                    : q.isNotEmpty
                        ? ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              8,
                              6,
                              8,
                              24 + MediaQuery.paddingOf(context).bottom,
                            ),
                            itemCount: displayed.length,
                            itemBuilder: (_, idx) {
                              final item = displayed[idx];
                              return _PlaylistItemTile(
                                item: item,
                                reorderIndex: null,
                                onTap: () => _playQueue(context, ref, summary.items, startItem: item),
                                onRemove: () => _removeWithUndo(
                                  summary,
                                  item,
                                  summary.items.indexOf(item),
                                ),
                              );
                            },
                          )
                        : ReorderableListView.builder(
                            buildDefaultDragHandles: false,
                            padding: EdgeInsets.fromLTRB(
                              8,
                              6,
                              8,
                              24 + MediaQuery.paddingOf(context).bottom,
                            ),
                            itemCount: displayed.length,
                            onReorderItem: (oldIdx, newIdx) => _onReorder(summary, oldIdx, newIdx),
                            itemBuilder: (_, idx) {
                              final item = displayed[idx];
                              return _PlaylistItemTile(
                                key: ValueKey('pl_item_${summary.playlist.id}_${item.file.id}'),
                                item: item,
                                reorderIndex: idx,
                                onTap: () => _playQueue(context, ref, summary.items, startItem: item),
                                onRemove: () => _removeWithUndo(summary, item, idx),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _PlaylistItemTile extends StatelessWidget {
  const _PlaylistItemTile({
    super.key,
    required this.item,
    required this.reorderIndex,
    required this.onTap,
    required this.onRemove,
  });

  final MediaItemView item;
  final int? reorderIndex;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subParts = <String>[
      item.isVideo ? 'Video' : (item.metadata?.artist ?? 'Audio'),
      if (item.file.durationMs > 0) Formatters.duration(item.file.durationMs),
    ];

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 8, right: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: MediaThumbnail(
        item: item,
        width: item.isVideo ? 62 : 44,
        height: 44,
        borderRadius: 7,
        showOverlays: false,
      ),
      title: Text(
        item.file.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subParts.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Remove from playlist',
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: Icon(Icons.close_rounded, size: 18, color: scheme.onSurfaceVariant),
          ),
          if (reorderIndex != null)
            ReorderableDragStartListener(
              index: reorderIndex!,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Icon(
                  Icons.drag_handle_rounded,
                  size: 19,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _PlaylistFormResult {
  const _PlaylistFormResult({required this.name, required this.description});

  final String name;
  final String description;
}

class _PlaylistFormDialog extends StatefulWidget {
  const _PlaylistFormDialog({
    required this.title,
    required this.submitLabel,
    this.initialName = '',
    this.initialDescription = '',
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final String initialDescription;

  @override
  State<_PlaylistFormDialog> createState() => _PlaylistFormDialogState();
}

class _PlaylistFormDialogState extends State<_PlaylistFormDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.initialName);
  late final TextEditingController _descCtrl = TextEditingController(text: widget.initialDescription);
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _nameCtrl.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _error = 'Enter a playlist name');
      return;
    }
    Navigator.of(context).pop(
      _PlaylistFormResult(name: trimmed, description: _descCtrl.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Playlist name',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppTheme.accent),
          onPressed: _submit,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

class _AddMediaPickerSheet extends ConsumerStatefulWidget {
  const _AddMediaPickerSheet({
    required this.playlistId,
    required this.playlistName,
    required this.existingIds,
    this.initialTab = 0,
  });

  final int playlistId;
  final String playlistName;
  final Set<int> existingIds;
  final int initialTab;

  @override
  ConsumerState<_AddMediaPickerSheet> createState() => _AddMediaPickerSheetState();
}

class _AddMediaPickerSheetState extends ConsumerState<_AddMediaPickerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 2),
  );
  final Set<int> _selected = {};
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _addSelected() async {
    if (_selected.isEmpty) return;
    final count = _selected.length;
    await ref
        .read(mediaRepositoryProvider)
        .addItemsToPlaylist(widget.playlistId, _selected.toList());
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2400),
          content: Text('Added $count item${count == 1 ? '' : 's'} to "${widget.playlistName}"'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final videos = ref.watch(allVideosProvider).value ?? const <MediaItemView>[];
    final audio = ref.watch(allAudioProvider).value ?? const <MediaItemView>[];
    final scanState = ref.watch(scanControllerProvider);
    final scheme = Theme.of(context).colorScheme;

    final pool = switch (_tabs.index) {
      1 => videos,
      2 => audio,
      _ => [...videos, ...audio],
    };

    final q = _search.trim().toLowerCase();
    final filtered = q.isEmpty
        ? pool
        : pool
            .where((i) =>
                i.file.title.toLowerCase().contains(q) ||
                i.file.folderName.toLowerCase().contains(q) ||
                (i.metadata?.artist ?? '').toLowerCase().contains(q))
            .toList();

    final selectable = filtered.where((i) => !widget.existingIds.contains(i.file.id)).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Media',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'To "${widget.playlistName}"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.2, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (selectable.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() {
                      final allSelected = selectable.every((i) => _selected.contains(i.file.id));
                      if (allSelected) {
                        for (final i in selectable) {
                          _selected.remove(i.file.id);
                        }
                      } else {
                        for (final i in selectable) {
                          _selected.add(i.file.id);
                        }
                      }
                    }),
                    child: Text(
                      selectable.every((i) => _selected.contains(i.file.id))
                          ? 'Deselect all'
                          : 'Select all',
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, size: 19),
                hintText: 'Search videos or music...',
                isDense: true,
                filled: true,
                fillColor: scheme.surfaceContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: 'All (${videos.length + audio.length})'),
              Tab(text: 'Videos (${videos.length})'),
              Tab(text: 'Music (${audio.length})'),
            ],
          ),
          Expanded(
            child: pool.isEmpty
                ? _CenteredMessage(
                    icon: Icons.perm_media_outlined,
                    title: 'No media found',
                    subtitle: scanState.isScanning
                        ? 'Scanning device storage...'
                        : 'Scan your device to pick videos or music.',
                    primaryLabel: scanState.isScanning ? 'Scanning...' : 'Scan Device',
                    onPrimary: () {
                      if (!scanState.isScanning) {
                        ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
                      }
                    },
                  )
                : filtered.isEmpty
                    ? _CenteredMessage(
                        icon: Icons.search_off_rounded,
                        title: 'No matches',
                        subtitle: 'Try a different search term.',
                        primaryLabel: 'Clear Search',
                        onPrimary: () => setState(() => _search = ''),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        itemCount: filtered.length,
                        itemBuilder: (_, idx) {
                          final item = filtered[idx];
                          final alreadyAdded = widget.existingIds.contains(item.file.id);
                          final checked = alreadyAdded || _selected.contains(item.file.id);
                          return CheckboxListTile(
                            value: checked,
                            onChanged: alreadyAdded
                                ? null
                                : (val) => setState(() {
                                      if (val == true) {
                                        _selected.add(item.file.id);
                                      } else {
                                        _selected.remove(item.file.id);
                                      }
                                    }),
                            secondary: MediaThumbnail(
                              item: item,
                              width: item.isVideo ? 56 : 42,
                              height: 42,
                              borderRadius: 6,
                              showOverlays: false,
                            ),
                            title: Text(
                              item.file.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.8, fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              alreadyAdded
                                  ? 'Already in playlist'
                                  : '${item.isVideo ? 'Video' : 'Audio'}'
                                      '${item.file.durationMs > 0 ? ' · ${Formatters.duration(item.file.durationMs)}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.8, color: scheme.onSurfaceVariant),
                            ),
                          );
                        },
                      ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _selected.isEmpty ? null : _addSelected,
                  child: Text(
                    _selected.isEmpty
                        ? 'Select items to add'
                        : 'Add ${_selected.length} item${_selected.length == 1 ? '' : 's'}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
