import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/video_player_controller.dart';
import '../widgets/delete_helper.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key, this.folderPath, this.folderTitle});

  final String? folderPath;
  final String? folderTitle;

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  bool _gridView = true;
  bool _showFoldersTab = false;
  bool _searchOpen = false;
  String _search = '';
  String _formatFilter = 'All';
  MediaSortOption _sort = MediaSortOption.date;
  bool _ascending = false;
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _gridView = ref.read(appPreferencesProvider).defaultGridView;
  }

  bool get _selectionMode => _selected.isNotEmpty;
  bool get _isFolderDetail => widget.folderPath != null;

  void _toggleSelect(int id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  void _clearSelection() => setState(_selected.clear);

  List<MediaItemView> _filterAndSort(List<MediaItemView> source) {
    var list = source.where((i) {
      if (_isFolderDetail) {
        return i.file.folderPath == widget.folderPath;
      }
      return i.isVideo;
    }).toList();

    if (_formatFilter != 'All') {
      final fmt = _formatFilter.toLowerCase();
      list = list.where((i) => i.file.format.toLowerCase() == fmt).toList();
    }

    final q = _search.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((i) =>
              i.file.title.toLowerCase().contains(q) ||
              i.file.fileName.toLowerCase().contains(q) ||
              i.file.folderName.toLowerCase().contains(q))
          .toList();
    }

    list.sort((a, b) {
      final cmp = switch (_sort) {
        MediaSortOption.name => a.file.title.toLowerCase().compareTo(b.file.title.toLowerCase()),
        MediaSortOption.date => a.file.dateModifiedMs.compareTo(b.file.dateModifiedMs),
        MediaSortOption.duration => a.file.durationMs.compareTo(b.file.durationMs),
        MediaSortOption.size => a.file.fileSize.compareTo(b.file.fileSize),
      };
      return _ascending ? cmp : -cmp;
    });
    return list;
  }

  Future<void> _rescan() async {
    await ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
  }

  Future<void> _renameItem(MediaItemView item) async {
    final ctrl = TextEditingController(text: item.file.fileName);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    if (next != null && next.trim().isNotEmpty) {
      await ref.read(mediaRepositoryProvider).renameMediaTitle(item.file.id, next);
      ref.read(libraryRevisionProvider.notifier).bump();
    }
  }

  Future<void> _addIdsToPlaylist(List<int> ids) async {
    final playlists = await ref.read(mediaRepositoryProvider).getPlaylists();
    if (!mounted) return;
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Add to Playlist'),
        children: [
          for (final p in playlists)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p.playlist.id),
              child: Text('${p.playlist.name} (${p.itemCount})'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, -1),
            child: const Text('+ New Playlist', style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
    if (chosen == null) return;
    var targetId = chosen;
    if (chosen == -1) {
      final created = await ref.read(mediaRepositoryProvider).createPlaylist('My Videos');
      targetId = created.id;
    }
    await ref.read(mediaRepositoryProvider).addItemsToPlaylist(targetId, ids);
    _clearSelection();
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2200),
          content: Text('Added ${ids.length} item${ids.length == 1 ? '' : 's'} to playlist'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => context.push('/playlists'),
          ),
        ),
      );
  }

  Future<void> _shareItems(List<MediaItemView> items) async {
    final bridge = ref.read(nativeMediaBridgeProvider);
    final files = <XFile>[];
    for (final i in items) {
      if (i.file.uri.isEmpty || i.file.uri.startsWith('http')) continue;
      if (i.file.uri.startsWith('/')) {
        files.add(XFile(i.file.uri));
      } else {
        final resolved = await bridge.resolvePlayablePath(i.file.uri, contentUri: i.file.contentUri);
        if (resolved.startsWith('/')) {
          files.add(XFile(resolved));
        }
      }
    }
    if (files.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2200),
            content: Text('This file cannot be shared directly from storage.'),
          ),
        );
      return;
    }
    await SharePlus.instance.share(ShareParams(files: files));
  }

  void _showItemMenu(MediaItemView item) {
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
            ListTile(
              leading: MediaThumbnail(item: item, width: 56, height: 34, borderRadius: 6, showOverlays: false),
              title: Text(item.file.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${item.file.folderName} · ${Formatters.fileSize(item.file.fileSize)} · ${item.file.format.toUpperCase()}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: item.isFavorite ? AppTheme.accent : null,
              ),
              title: Text(item.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
              onTap: () async {
                Navigator.pop(ctx);
                final isFav = await ref.read(mediaRepositoryProvider).toggleFavorite(item.file.id);
                ref.read(videoPlaybackProvider.notifier).setFavoriteForId(item.file.id, isFav);
                ref.read(libraryRevisionProvider.notifier).bump();
                if (!mounted) return;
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
            ListTile(
              leading: const Icon(Icons.playlist_add_rounded),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(ctx);
                _addIdsToPlaylist([item.file.id]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _renameItem(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline_rounded),
              title: const Text('Move to Private Folder'),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(mediaRepositoryProvider).setMediaPrivate([item.file.id], true);
                ref.read(libraryRevisionProvider.notifier).bump();
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    const SnackBar(
                      persist: false,
                      duration: Duration(milliseconds: 1600),
                      content: Text('Moved to Private Folder'),
                    ),
                  );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(ctx);
                _shareItems([item]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppTheme.accent),
              title: const Text('Delete from Device', style: TextStyle(color: AppTheme.accent)),
              onTap: () async {
                Navigator.pop(ctx);
                await DeleteMediaHelper.showDeleteSheet(context, ref, [item]);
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
    ref.listen<bool>(
      appPreferencesProvider.select((p) => p.defaultGridView),
      (prev, next) {
        if (prev != null && prev != next && mounted && _gridView != next) {
          setState(() => _gridView = next);
        }
      },
    );
    final videosAsync = ref.watch(allVideosProvider);
    final scanState = ref.watch(scanControllerProvider);
    final allRaw = videosAsync.value ?? const <MediaItemView>[];

    final presentFormats = allRaw
        .where((i) => _isFolderDetail ? i.file.folderPath == widget.folderPath : i.isVideo)
        .map((i) => i.file.format.toUpperCase())
        .where((f) => f.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final filtered = _filterAndSort(allRaw);

    final byFolder = <String, List<MediaItemView>>{};
    for (final v in allRaw) {
      byFolder.putIfAbsent(v.file.folderPath, () => []).add(v);
    }
    final folderEntries = byFolder.entries.toList()
      ..sort((a, b) => a.value.first.file.folderName.toLowerCase().compareTo(
            b.value.first.file.folderName.toLowerCase(),
          ));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: _isFolderDetail ? 0 : 16,
        title: _selectionMode
            ? Text('${_selected.length} selected')
            : _searchOpen
                ? TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search videos...',
                      border: InputBorder.none,
                    ),
                  )
                : _isFolderDetail
                    ? Text(widget.folderTitle!)
                    : const MediaFlowAppBarTitle(title: 'Videos'),
        actions: _selectionMode
            ? [
                IconButton(
                  tooltip: 'Select all',
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => setState(() => _selected.addAll(filtered.map((e) => e.file.id))),
                ),
                IconButton(
                  tooltip: 'Add to playlist',
                  icon: const Icon(Icons.playlist_add_rounded),
                  onPressed: () => _addIdsToPlaylist(_selected.toList()),
                ),
                IconButton(
                  tooltip: 'Move to Private',
                  icon: const Icon(Icons.lock_outline_rounded),
                  onPressed: () async {
                    await ref.read(mediaRepositoryProvider).setMediaPrivate(_selected.toList(), true);
                    _clearSelection();
                    ref.read(libraryRevisionProvider.notifier).bump();
                  },
                ),
                IconButton(
                  tooltip: 'Delete selected',
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accent),
                  onPressed: () async {
                    final targets = filtered.where((i) => _selected.contains(i.file.id)).toList();
                    final deleted = await DeleteMediaHelper.showDeleteSheet(context, ref, targets);
                    if (deleted && mounted) _clearSelection();
                  },
                ),
                IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _clearSelection,
                ),
              ]
            : [
                IconButton(
                  tooltip: _searchOpen ? 'Close search' : 'Search',
                  icon: Icon(_searchOpen ? Icons.close_rounded : Icons.search_rounded),
                  onPressed: () => setState(() {
                    _searchOpen = !_searchOpen;
                    if (!_searchOpen) _search = '';
                  }),
                ),
                IconButton(
                  tooltip: 'Storage Cleanup',
                  icon: const Icon(Icons.cleaning_services_outlined),
                  onPressed: () => context.push('/cleanup'),
                ),
                const SizedBox(width: 4),
              ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: _rescan,
        child: Column(
          children: [
            if (!_isFolderDetail)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text('All Videos (${allRaw.length})')),
                      ButtonSegment(value: true, label: Text('Folders (${folderEntries.length})')),
                    ],
                    selected: {_showFoldersTab},
                    onSelectionChanged: (s) => setState(() => _showFoldersTab = s.first),
                  ),
                ),
              ),

            if (!_showFoldersTab && presentFormats.length > 1)
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final fmt in ['All', ...presentFormats])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(fmt),
                          selected: _formatFilter == fmt,
                          onSelected: (_) => setState(() => _formatFilter = fmt),
                        ),
                      ),
                  ],
                ),
              ),

            if (!_showFoldersTab)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
                child: Row(
                  children: [
                    PopupMenuButton<MediaSortOption>(
                      tooltip: 'Sort videos',
                      onSelected: (opt) {
                        setState(() {
                          if (_sort == opt) {
                            _ascending = !_ascending;
                          } else {
                            _sort = opt;
                          }
                        });
                      },
                      itemBuilder: (_) => [
                        for (final opt in MediaSortOption.values)
                          PopupMenuItem(
                            value: opt,
                            child: Row(
                              children: [
                                Expanded(child: Text('Sort by ${opt.label}')),
                                if (_sort == opt)
                                  Icon(
                                    _ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                    size: 16,
                                    color: AppTheme.accent,
                                  ),
                              ],
                            ),
                          ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sort_rounded, size: 16),
                            const SizedBox(width: 5),
                            Text('Sort: ${_sort.label}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                            Icon(_ascending ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: _gridView ? 'List view' : 'Grid view',
                      icon: Icon(_gridView ? Icons.view_list_rounded : Icons.grid_view_rounded, size: 20),
                      onPressed: () => setState(() => _gridView = !_gridView),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: videosAsync.isLoading && allRaw.isEmpty
                  ? const VideoGridShimmer()
                  : _showFoldersTab && !_isFolderDetail
                      ? _buildFolderList(folderEntries, scanState.isScanning)
                      : _buildVideoCollection(filtered, scanState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFolderList(List<MapEntry<String, List<MediaItemView>>> entries, bool scanning) {
    if (entries.isEmpty) return _emptyState(scanning);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final items = entries[idx].value;
        final sample = items.first;
        final totalBytes = items.fold<int>(0, (s, e) => s + e.file.fileSize);
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: const IconBadge(icon: Icons.folder_rounded, size: 42, iconSize: 21),
            title: Text(
              sample.file.folderName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${items.length} video${items.length == 1 ? '' : 's'} · ${Formatters.fileSize(totalBytes)}',
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            trailing: const Icon(Icons.chevron_right_rounded, size: 20),
            onTap: () {
              final ep = Uri.encodeComponent(entries[idx].key);
              final et = Uri.encodeComponent(sample.file.folderName);
              context.push('/folder?path=$ep&title=$et');
            },
          ),
        );
      },
    );
  }

  Widget _buildVideoCollection(List<MediaItemView> items, ScanControllerState scanState) {
    if (items.isEmpty) return _emptyState(scanState.isScanning);

    if (_gridView) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final tileW = ((constraints.maxWidth - 32 - 12) / 2).clamp(120.0, 420.0);
          final thumbH = tileW * 9 / 16;
          final scaler = MediaQuery.textScalerOf(context);
          final metaH = scaler.scale(13) * 1.45 + 2 + scaler.scale(11) * 1.45 + 8;
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              mainAxisExtent: thumbH + 6 + metaH,
            ),
            itemCount: items.length,
            itemBuilder: (context, idx) {
          final item = items[idx];
          final selected = _selected.contains(item.file.id);
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              if (_selectionMode) {
                _toggleSelect(item.file.id);
              } else {
                ref.read(videoPlaybackProvider.notifier).openMedia(item, queue: items);
                context.push('/video-player');
              }
            },
            onLongPress: () => _toggleSelect(item.file.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: selected ? Border.all(color: AppTheme.accent, width: 2) : null,
                        ),
                        child: MediaThumbnail(item: item, borderRadius: 9, showPlayButton: true),
                      ),
                      if (selected)
                        const Positioned(
                          top: 6,
                          left: 6,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: AppTheme.accent,
                            child: Icon(Icons.check_rounded, size: 13, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.file.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${Formatters.fileSize(item.file.fileSize)} · ${item.file.folderName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        icon: const Icon(Icons.more_vert_rounded),
                        onPressed: () => _showItemMenu(item),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
            },
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final item = items[idx];
        final selected = _selected.contains(item.file.id);
        return Card(
          clipBehavior: Clip.antiAlias,
          color: selected ? AppTheme.accent.withValues(alpha: 0.12) : null,
          child: InkWell(
            onTap: () {
              if (_selectionMode) {
                _toggleSelect(item.file.id);
              } else {
                ref.read(videoPlaybackProvider.notifier).openMedia(item, queue: items);
                context.push('/video-player');
              }
            },
            onLongPress: () => _toggleSelect(item.file.id),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Stack(
                    children: [
                      MediaThumbnail(item: item, width: 116, height: 66, borderRadius: 8, showPlayButton: true),
                      if (selected)
                        const Positioned(
                          top: 5,
                          left: 5,
                          child: CircleAvatar(
                            radius: 9,
                            backgroundColor: AppTheme.accent,
                            child: Icon(Icons.check_rounded, size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.file.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.25),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.file.folderName} · ${Formatters.fileSize(item.file.fileSize)} · ${item.file.format.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.8, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    onPressed: () => _showItemMenu(item),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _emptyState(bool scanning) {
    if (scanning) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accent),
                ),
                const SizedBox(width: 10),
                Text(
                  'Scanning your device for videos...',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Expanded(child: VideoGridShimmer(itemCount: 6)),
        ],
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconBadge(icon: Icons.video_library_outlined, size: 52, iconSize: 26, radius: 14),
            const SizedBox(height: 14),
            const Text('No videos found', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              'Check media permissions or enable All Files Access to scan every folder on your phone.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _rescan,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Scan Device'),
                ),
                OutlinedButton.icon(
                  onPressed: () => ref.read(mediaScannerServiceProvider).openAllFilesAccessSettings(),
                  icon: const Icon(Icons.folder_special_outlined, size: 18),
                  label: const Text('All Files Access'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
