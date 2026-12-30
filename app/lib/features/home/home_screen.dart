import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/permission_prompt_sheet.dart';
import '../widgets/ui_kit.dart';

/// Clean, editorial media-first Home screen.
/// Uses edge-to-edge horizontal carousels, a single pill quick-access strip,
/// a featured Continue Watching hero, and one calm empty state (no stacked boxes).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _scanNow(BuildContext context, WidgetRef ref) async {
    final res = await ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
    if (!context.mounted) return;
    final msg = res.permissionDenied
        ? 'Allow media access to load your videos and music.'
        : 'Found ${res.videosFound} videos and ${res.audioFound} audio files';
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2500),
          content: Text(msg),
        ),
      );
  }

  void _openItem(BuildContext context, WidgetRef ref, MediaItemView item, List<MediaItemView> list) {
    final prefs = ref.read(appPreferencesProvider);
    if (item.isVideo) {
      ref.read(videoPlaybackProvider.notifier).openMedia(
            item,
            queue: list.where((e) => e.isVideo).toList(),
            resume: prefs.autoResumeVideo,
          );
      context.push('/video-player');
    } else {
      ref.read(audioPlaybackProvider.notifier).playTrack(
            item,
            queue: list.where((e) => e.isAudio).toList(),
          );
      context.push('/audio-player');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanState = ref.watch(scanControllerProvider);
    final stats = ref.watch(mediaStatsProvider).value;
    final folders = ref.watch(foldersProvider).value ?? const [];
    final continueItems = ref.watch(continueWatchingProvider).value ?? const <MediaItemView>[];
    final videosAsync = ref.watch(allVideosProvider);
    final videos = videosAsync.value ?? const <MediaItemView>[];
    final audio = ref.watch(allAudioProvider).value ?? const <MediaItemView>[];
    final playlists = ref.watch(playlistsProvider).value ?? const <PlaylistSummary>[];
    final activeAudio = ref.watch(audioPlaybackProvider);
    final deletedCount = ref.watch(deletedItemsProvider).value?.length ?? 0;

    final hasAnyMedia = videos.isNotEmpty || audio.isNotEmpty;
    final isLoadingInitial = (videosAsync.isLoading || scanState.isScanning) && !hasAnyMedia;
    final perm = scanState.permission;
    final showSlimPermissionBanner =
        hasAnyMedia && !perm.hasAllFilesAccess && (perm.needsPermission || perm.isPartialAccess);

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MediaFlowLogo(size: 24),
            const SizedBox(width: 9),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Vid4',
                      style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface),
                    ),
                    TextSpan(
                      text: '.org',
                      style: TextStyle(fontWeight: FontWeight.w400, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 20, letterSpacing: -0.45),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search videos',
            icon: const Icon(Icons.search_rounded, size: 22),
            onPressed: () => context.go('/videos'),
          ),
          IconButton(
            tooltip: 'Scan device',
            icon: scanState.isScanning
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accent),
                  )
                : const Icon(Icons.refresh_rounded, size: 22),
            onPressed: scanState.isScanning ? null : () => _scanNow(context, ref),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        onRefresh: () => _scanNow(context, ref),
        child: ListView(
          padding: const EdgeInsets.only(top: 6, bottom: 32),
          children: [
            // Single clean edge-to-edge quick-access pill strip (replaces stacked boxes + cramped 5-icon row).
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _NavPill(
                    icon: Icons.play_arrow_rounded,
                    label: 'Videos',
                    count: hasAnyMedia ? (stats?.videoCount ?? videos.length) : null,
                    onTap: () => context.go('/videos'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.music_note_rounded,
                    label: 'Music',
                    count: hasAnyMedia ? (stats?.audioCount ?? audio.length) : null,
                    onTap: () => context.go('/music'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.download_rounded,
                    label: 'Downloader',
                    onTap: () => context.push('/downloader'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.folder_outlined,
                    label: 'Folders',
                    count: hasAnyMedia ? folders.length : null,
                    onTap: () => context.push('/folders'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.queue_music_rounded,
                    label: 'Playlists',
                    onTap: () => context.push('/playlists'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.favorite_border_rounded,
                    label: 'Favorites',
                    onTap: () => context.push('/favorites'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.equalizer_rounded,
                    label: 'Equalizer',
                    onTap: () => context.push('/equalizer'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.cleaning_services_outlined,
                    label: 'Cleanup',
                    onTap: () => context.push('/cleanup'),
                  ),
                  const SizedBox(width: 8),
                  _NavPill(
                    icon: Icons.delete_outline_rounded,
                    label: 'Trash',
                    count: deletedCount > 0 ? deletedCount : null,
                    highlightCount: deletedCount > 0,
                    onTap: () => context.push('/trash'),
                  ),
                ],
              ),
            ),

            if (showSlimPermissionBanner) ...[
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _CompactAccessBanner(
                  text: perm.needsPermission
                      ? 'Grant media access to keep your library updated.'
                      : 'Limited access enabled — allow all folders to see everything.',
                  actionLabel: perm.needsPermission ? 'Allow' : 'Manage',
                  onTap: () => PermissionPromptSheet.show(context),
                ),
              ),
            ],

            if (isLoadingInitial) ...[
              const SizedBox(height: 20),
              const _HomeLoadingSkeleton(),
            ] else if (!hasAnyMedia && !scanState.isScanning) ...[
              const SizedBox(height: 24),
              _EmptyHomeView(
                onAllowAndScan: () => PermissionPromptSheet.show(context),
                onPickFolder: () async {
                  final count = await ref.read(mediaScannerServiceProvider).pickAndScanFolder();
                  ref.read(libraryRevisionProvider.notifier).bump();
                  if (!context.mounted || count == 0) return;
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        persist: false,
                        duration: const Duration(milliseconds: 2400),
                        content: Text('Added $count file${count == 1 ? '' : 's'}'),
                      ),
                    );
                },
                onLoadSamples: () async {
                  await ref.read(mediaRepositoryProvider).seedDemoShowcaseIfRequested();
                  ref.read(libraryRevisionProvider.notifier).bump();
                },
              ),
            ] else ...[
              // 1. Continue Watching: Featured 16:9 Hero + optional secondary rail
              if (continueItems.isNotEmpty) ...[
                const SizedBox(height: 20),
                _SectionHeader(
                  title: 'Continue Watching',
                  action: 'History',
                  onAction: () => context.push('/history'),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ContinueHeroCard(
                    item: continueItems.first,
                    onTap: () => _openItem(context, ref, continueItems.first, continueItems),
                  ),
                ),
                if (continueItems.length > 1) ...[
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 1; i < continueItems.length; i++) ...[
                          if (i > 1) const SizedBox(width: 12),
                          _VideoRailTile(
                            item: continueItems[i],
                            width: 176,
                            height: 99,
                            subtitle: 'At ${Formatters.duration(continueItems[i].resumePositionMs)} · ${continueItems[i].file.folderName}',
                            onTap: () => _openItem(context, ref, continueItems[i], continueItems),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],

              // 2. Recent Videos: clean borderless edge-to-edge 16:9 carousel
              if (videos.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Recent Videos',
                  action: 'See All',
                  onAction: () => context.go('/videos'),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < videos.take(12).length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        _VideoRailTile(
                          item: videos[i],
                          width: 184,
                          height: 104,
                          subtitle: '${videos[i].file.folderName} · ${Formatters.fileSize(videos[i].file.fileSize)}',
                          onTap: () => _openItem(context, ref, videos[i], videos),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // 3. Recent Music: clean borderless editorial track list
              if (audio.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Recent Music',
                  action: 'See All',
                  onAction: () => context.go('/music'),
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < audio.take(5).length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 76,
                      endIndent: 16,
                      color: scheme.outline.withValues(alpha: 0.45),
                    ),
                  _MusicTrackRow(
                    track: audio[i],
                    isActive: activeAudio.current?.file.id == audio[i].file.id,
                    isPlaying: activeAudio.isPlaying,
                    onTap: () => _openItem(context, ref, audio[i], audio),
                  ),
                ],
              ],

              // 4. Playlists strip (only shown when user has created playlists)
              if (playlists.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Your Playlists',
                  action: 'Manage',
                  onAction: () => context.push('/playlists'),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < playlists.take(8).length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        _PlaylistChipCard(
                          summary: playlists[i],
                          onTap: () => context.push('/playlists'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.highlightCount = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final bool highlightCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: StadiumBorder(
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.72), width: 0.7),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15.5, color: scheme.onSurface),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Text(
                  count! > 99 ? '99+' : '$count',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: highlightCount ? AppTheme.accent : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactAccessBanner extends StatelessWidget {
  const _CompactAccessBanner({
    required this.text,
    required this.actionLabel,
    required this.onTap,
  });

  final String text;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.7), width: 0.7),
      ),
      child: Row(
        children: [
          Icon(Icons.folder_open_rounded, size: 17, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant, height: 1.3),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.accent,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onTap,
            child: Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

class _ContinueHeroCard extends StatelessWidget {
  const _ContinueHeroCard({required this.item, required this.onTap});

  final MediaItemView item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = item.progressFraction;
    final subParts = <String>[
      'Left off at ${Formatters.duration(item.resumePositionMs)}',
      item.file.folderName,
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Material(
        color: const Color(0xFF141418),
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MediaThumbnail(
                  item: item,
                  borderRadius: 0,
                  showOverlays: false,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.42, 1.0],
                      colors: [
                        Color(0x00000000),
                        Color(0x28000000),
                        Color(0xD6000000),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.file.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subParts.join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xD1F4F4F5),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accent,
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                ),
                if (progress > 0.01)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoRailTile extends StatelessWidget {
  const _VideoRailTile({
    required this.item,
    required this.width,
    required this.height,
    required this.subtitle,
    required this.onTap,
  });

  final MediaItemView item;
  final double width;
  final double height;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MediaThumbnail(
              item: item,
              width: width,
              height: height,
              borderRadius: 10,
              showPlayButton: true,
            ),
            const SizedBox(height: 7),
            Text(
              item.file.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.2, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 1.5),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _MusicTrackRow extends StatelessWidget {
  const _MusicTrackRow({
    required this.track,
    required this.isActive,
    required this.isPlaying,
    required this.onTap,
  });

  final MediaItemView track;
  final bool isActive;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final artist = track.metadata?.artist ?? 'Unknown Artist';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            MediaThumbnail(
              item: track,
              width: 48,
              height: 48,
              borderRadius: 8,
              showOverlays: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.file.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? AppTheme.accent : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (isActive)
              MiniEqIndicator(isPlaying: isPlaying, size: 16)
            else if (track.file.durationMs > 0)
              Text(
                Formatters.duration(track.file.durationMs),
                style: TextStyle(fontSize: 11.8, color: scheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistChipCard extends StatelessWidget {
  const _PlaylistChipCard({required this.summary, required this.onTap});

  final PlaylistSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasArt = summary.items.isNotEmpty;
    return SizedBox(
      width: 126,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasArt)
              MediaThumbnail(
                item: summary.items.first,
                width: 126,
                height: 126,
                borderRadius: 10,
                showOverlays: false,
              )
            else
              Container(
                width: 126,
                height: 126,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.outline.withValues(alpha: 0.65), width: 0.7),
                ),
                child: Icon(Icons.queue_music_rounded, size: 32, color: scheme.onSurfaceVariant),
              ),
            const SizedBox(height: 6),
            Text(
              summary.playlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              '${summary.itemCount} item${summary.itemCount == 1 ? '' : 's'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.2, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHomeView extends StatelessWidget {
  const _EmptyHomeView({
    required this.onAllowAndScan,
    required this.onPickFolder,
    required this.onLoadSamples,
  });

  final VoidCallback onAllowAndScan;
  final VoidCallback onPickFolder;
  final VoidCallback onLoadSamples;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          children: [
            const MediaFlowLogo(size: 56),
            const SizedBox(height: 18),
            const Text(
              'Your library is empty',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'Allow media access to discover videos and music on this device, or pick a folder directly.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, height: 1.45, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onAllowAndScan,
                child: const Text('Allow & Scan'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onPickFolder,
                child: const Text('Pick Folder'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
              onPressed: onLoadSamples,
              child: const Text('Explore sample catalog'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeLoadingSkeleton extends StatelessWidget {
  const _HomeLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ShimmerGroup(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: 152, height: 16, radius: 6),
            SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ShimmerBox(height: 180, radius: 14),
            ),
            SizedBox(height: 22),
            ShimmerBox(width: 124, height: 16, radius: 6),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: ShimmerBox(height: 92, radius: 12)),
                SizedBox(width: 10),
                Expanded(child: ShimmerBox(height: 92, radius: 12)),
              ],
            ),
            SizedBox(height: 22),
            ShimmerBox(width: 118, height: 16, radius: 6),
            SizedBox(height: 10),
            Row(
              children: [
                ShimmerBox(width: 48, height: 48, radius: 10),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 12, radius: 6),
                      SizedBox(height: 7),
                      ShimmerBox(width: 120, height: 10, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ShimmerBox(width: 48, height: 48, radius: 10),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 12, radius: 6),
                      SizedBox(height: 7),
                      ShimmerBox(width: 140, height: 10, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.25,
              ),
            ),
          ),
          if (action != null && onAction != null)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 16, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
