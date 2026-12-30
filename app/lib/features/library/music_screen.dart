import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../widgets/delete_helper.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

class MusicScreen extends ConsumerStatefulWidget {
  const MusicScreen({super.key});

  @override
  ConsumerState<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends ConsumerState<MusicScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  bool _searchOpen = false;
  String _search = '';
  String _formatFilter = 'All';
  MediaSortOption _sort = MediaSortOption.name;
  final Set<int> _selected = {};

  bool get _selectionMode => _selected.isNotEmpty;

  void _toggleSelect(int id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  void _clearSelection() => setState(_selected.clear);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<MediaItemView> _filterAndSort(List<MediaItemView> source) {
    var list = source;
    if (_formatFilter != 'All') {
      final fmt = _formatFilter.toLowerCase();
      list = list.where((t) => t.file.format.toLowerCase() == fmt).toList();
    }
    final q = _search.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((t) =>
              t.file.title.toLowerCase().contains(q) ||
              (t.metadata?.artist ?? '').toLowerCase().contains(q) ||
              (t.metadata?.album ?? '').toLowerCase().contains(q))
          .toList();
    }
    list = List<MediaItemView>.from(list)
      ..sort((a, b) => switch (_sort) {
            MediaSortOption.name => a.file.title.toLowerCase().compareTo(b.file.title.toLowerCase()),
            MediaSortOption.date => b.file.dateModifiedMs.compareTo(a.file.dateModifiedMs),
            MediaSortOption.duration => b.file.durationMs.compareTo(a.file.durationMs),
            MediaSortOption.size => b.file.fileSize.compareTo(a.file.fileSize),
          });
    return list;
  }

  void _playAll(List<MediaItemView> tracks, {bool shuffle = false}) {
    if (tracks.isEmpty) return;
    final list = List<MediaItemView>.from(tracks);
    if (shuffle) list.shuffle(math.Random());
    ref.read(audioPlaybackProvider.notifier).playTrack(list.first, queue: list);
    context.push('/audio-player');
  }

  @override
  Widget build(BuildContext context) {
    final audioAsync = ref.watch(allAudioProvider);
    final activeAudio = ref.watch(audioPlaybackProvider);
    final scanState = ref.watch(scanControllerProvider);
    final raw = audioAsync.value ?? const <MediaItemView>[];
    final presentFormats = raw.map((e) => e.file.format.toUpperCase()).where((f) => f.isNotEmpty).toSet().toList()..sort();
    final tracks = _filterAndSort(raw);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: _selectionMode
            ? Text('${_selected.length} selected')
            : _searchOpen
                ? TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search tracks, albums, artists...',
                      border: InputBorder.none,
                    ),
                  )
                : const MediaFlowAppBarTitle(title: 'Music'),
        actions: _selectionMode
            ? [
                IconButton(
                  tooltip: 'Select all',
                  icon: const Icon(Icons.select_all_rounded),
                  onPressed: () => setState(() => _selected.addAll(tracks.map((e) => e.file.id))),
                ),
                IconButton(
                  tooltip: 'Delete selected',
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accent),
                  onPressed: () async {
                    final targets = tracks.where((t) => _selected.contains(t.file.id)).toList();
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
                  tooltip: 'Equalizer',
                  icon: const Icon(Icons.equalizer_rounded),
                  onPressed: () => context.push('/equalizer'),
                ),
                PopupMenuButton<MediaSortOption>(
                  tooltip: 'Sort',
                  icon: const Icon(Icons.sort_rounded),
                  onSelected: (opt) => setState(() => _sort = opt),
                  itemBuilder: (_) => [
                    for (final opt in MediaSortOption.values)
                      PopupMenuItem(value: opt, child: Text('Sort by ${opt.label}')),
                  ],
                ),
              ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Tracks'),
            Tab(text: 'Albums'),
            Tab(text: 'Artists'),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: () => ref.read(scanControllerProvider.notifier).scan(promptPermission: true),
        child: Column(
          children: [
            if (tracks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _playAll(tracks),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text('Play All'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _playAll(tracks, shuffle: true),
                        icon: const Icon(Icons.shuffle_rounded, size: 18),
                        label: const Text('Shuffle'),
                      ),
                    ),
                  ],
                ),
              ),
            if (presentFormats.length > 1) ...[
              const SizedBox(height: 6),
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
            ],
            Expanded(
              child: audioAsync.isLoading && raw.isEmpty
                  ? const MediaListShimmer()
                  : tracks.isEmpty
                      ? (scanState.isScanning
                          ? Column(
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
                                        'Scanning for audio files...',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Expanded(child: MediaListShimmer()),
                              ],
                            )
                          : Center(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const IconBadge(icon: Icons.music_note_rounded, size: 52, iconSize: 26, radius: 14),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'No audio files found',
                                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                                    ),
                                const SizedBox(height: 6),
                                Text(
                                  'Scan your device to load songs, recordings, and lossless audio.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                ),
                                if (!scanState.isScanning) ...[
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        ref.read(scanControllerProvider.notifier).scan(promptPermission: true),
                                    icon: const Icon(Icons.refresh_rounded, size: 18),
                                    label: const Text('Scan Device'),
                                  ),
                                ],
                                  ],
                                ),
                              ),
                            ))
                      : TabBarView(
                          controller: _tabs,
                          children: [
                            _tracksList(tracks, activeAudio.current?.file.id, activeAudio.isPlaying),
                            _groupedList(tracks, (t) => t.metadata?.album ?? 'Unknown Album', Icons.album_rounded),
                            _groupedList(tracks, (t) => t.metadata?.artist ?? 'Unknown Artist', Icons.person_rounded),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tracksList(List<MediaItemView> tracks, int? activeId, bool isPlaying) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 28),
      itemCount: tracks.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, idx) {
        final t = tracks[idx];
        final isActive = activeId == t.file.id;
        final isSelected = _selected.contains(t.file.id);
        return Container(
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accent.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(8, 3, 2, 3),
            leading: Stack(
              children: [
                MediaThumbnail(item: t, width: 48, height: 48, borderRadius: 8, showOverlays: false),
                if (isSelected)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white),
                  ),
              ],
            ),
            title: Text(
              t.file.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTheme.accent : null,
              ),
            ),
            subtitle: Text(
              '${t.metadata?.artist ?? "Unknown Artist"} · ${t.file.format.toUpperCase()}'
              '${t.file.durationMs > 0 ? ' · ${Formatters.duration(t.file.durationMs)}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isActive) ...[
                  MiniEqIndicator(isPlaying: isPlaying, size: 15),
                  const SizedBox(width: 2),
                ],
                PopupMenuButton<String>(
                  iconSize: 20,
                  onSelected: (action) async {
                    if (action == 'queue') {
                      ref.read(audioPlaybackProvider.notifier).addToQueue(t);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            persist: false,
                            duration: const Duration(milliseconds: 2200),
                            content: Text('Added "${t.file.title}" to queue'),
                          ),
                        );
                    } else if (action == 'playlist') {
                      final playlists = await ref.read(mediaRepositoryProvider).getPlaylists();
                      if (!context.mounted) return;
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
                        final created = await ref.read(mediaRepositoryProvider).createPlaylist('My Music');
                        targetId = created.id;
                      }
                      await ref.read(mediaRepositoryProvider).addItemsToPlaylist(targetId, [t.file.id]);
                      ref.read(libraryRevisionProvider.notifier).bump();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            persist: false,
                            duration: const Duration(milliseconds: 2000),
                            content: const Text('Added to playlist'),
                            action: SnackBarAction(
                              label: 'Open',
                              onPressed: () => context.push('/playlists'),
                            ),
                          ),
                        );
                    } else if (action == 'fav') {
                      final isFav = await ref.read(mediaRepositoryProvider).toggleFavorite(t.file.id);
                      ref.read(audioPlaybackProvider.notifier).setFavoriteForId(t.file.id, isFav);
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
                    } else if (action == 'delete') {
                      await DeleteMediaHelper.showDeleteSheet(context, ref, [t]);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'queue', child: Text('Add to queue')),
                    const PopupMenuItem(value: 'playlist', child: Text('Add to playlist')),
                    PopupMenuItem(value: 'fav', child: Text(t.isFavorite ? 'Remove favorite' : 'Add to favorites')),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete from Device', style: TextStyle(color: AppTheme.accent)),
                    ),
                  ],
                ),
              ],
            ),
            onLongPress: () => _toggleSelect(t.file.id),
            onTap: () {
              if (_selectionMode) {
                _toggleSelect(t.file.id);
              } else {
                ref.read(audioPlaybackProvider.notifier).playTrack(t, queue: tracks);
                context.push('/audio-player');
              }
            },
          ),
        );
      },
    );
  }

  Widget _groupedList(List<MediaItemView> tracks, String Function(MediaItemView) keyFn, IconData icon) {
    final map = <String, List<MediaItemView>>{};
    for (final t in tracks) {
      map.putIfAbsent(keyFn(t), () => []).add(t);
    }
    final keys = map.keys.toList()..sort();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      itemCount: keys.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final name = keys[idx];
        final list = map[name]!;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: IconBadge(icon: icon, size: 42, iconSize: 20),
            title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${list.length} track${list.length == 1 ? '' : 's'}'),
            trailing: const Icon(Icons.play_arrow_rounded),
            onTap: () {
              ref.read(audioPlaybackProvider.notifier).playTrack(list.first, queue: list);
              context.push('/audio-player');
            },
          ),
        );
      },
    );
  }
}
