import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/media_repository.dart';
import '../../state/app_providers.dart';

/// Reactive, minimal thumbnail / artwork widget.
///
/// Automatically enqueues on-demand native thumbnail generation for every visible
/// item (video preview frame or audio album art), rebuilds only this widget when
/// ready, and self-heals by regenerating once if the cached file was cleared/evicted.
class MediaThumbnail extends ConsumerStatefulWidget {
  const MediaThumbnail({
    super.key,
    required this.item,
    this.width,
    this.height,
    this.borderRadius = 10,
    this.showOverlays = true,
    this.showPlayButton = false,
  });

  final MediaItemView item;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showOverlays;
  final bool showPlayButton;

  @override
  ConsumerState<MediaThumbnail> createState() => _MediaThumbnailState();
}

class _MediaThumbnailState extends ConsumerState<MediaThumbnail> {
  int? _requestedId;
  String? _erroredPath;
  int _renderNonce = 0;

  @override
  void initState() {
    super.initState();
    _scheduleEnsure(forceRegenerate: false);
  }

  @override
  void didUpdateWidget(covariant MediaThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.file.id != widget.item.file.id) {
      _requestedId = null;
      _erroredPath = null;
      _scheduleEnsure(forceRegenerate: false);
    } else if (oldWidget.item.thumbnailPath != widget.item.thumbnailPath &&
        widget.item.thumbnailPath != null &&
        widget.item.thumbnailPath!.isNotEmpty) {
      _erroredPath = null;
    }
  }

  void _scheduleEnsure({required bool forceRegenerate}) {
    final item = widget.item;
    if (!forceRegenerate && _requestedId == item.file.id) return;
    _requestedId = item.file.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final livePath = ref.read(resolvedThumbnailsProvider)[item.file.id];
      final dbPath = item.thumbnailPath;
      final candidate = (livePath != null && livePath.isNotEmpty) ? livePath : dbPath;
      if (forceRegenerate || candidate == null || candidate.isEmpty) {
        ref.read(thumbnailServiceProvider).requestThumbnail(
              item,
              forceRegenerate: forceRegenerate,
            );
      } else {
        // Silently verify existing cached path on disk in case OS evicted cacheDir.
        ref.read(thumbnailServiceProvider).requestThumbnail(item);
      }
    });
  }

  void _handleLoadError(String failedPath) {
    if (_erroredPath == failedPath) return;
    _erroredPath = failedPath;
    _renderNonce++;
    try {
      FileImage(File(failedPath)).evict();
    } catch (_) {}
    final id = widget.item.file.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(resolvedThumbnailsProvider.notifier).remove(id);
      ref.read(thumbnailServiceProvider).requestThumbnail(
            widget.item,
            forceRegenerate: true,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final livePath = ref.watch(
      resolvedThumbnailsProvider.select((map) => map[item.file.id]),
    );
    final thumbPath = (livePath != null && livePath.isNotEmpty) ? livePath : item.thumbnailPath;
    final hasPath = thumbPath != null && thumbPath.isNotEmpty && thumbPath != _erroredPath;

    final showBadges = ref.watch(appPreferencesProvider).showQualityBadges;
    final quality = (item.isVideo && showBadges)
        ? Formatters.qualityBadge(item.file.width, item.file.height)
        : '';
    final progress = item.progressFraction;

    final w = widget.width;
    final decodeWidth = (w != null && w.isFinite && w > 0)
        ? (w * 2.5).round().clamp(160, 720)
        : 480;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPath)
              Image.file(
                File(thumbPath),
                key: ValueKey('${item.file.id}:$thumbPath:$_renderNonce'),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                cacheWidth: decodeWidth,
                frameBuilder: (_, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      _placeholder(item),
                      AnimatedOpacity(
                        opacity: frame == null ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        child: child,
                      ),
                    ],
                  );
                },
                errorBuilder: (_, _, _) {
                  _handleLoadError(thumbPath);
                  return _placeholder(item);
                },
              )
            else
              _placeholder(item),
            if (widget.showOverlays) ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.transparent, Color(0x8A000000)],
                  ),
                ),
              ),
              if (widget.showPlayButton && item.isVideo && hasPath)
                Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.50),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                  ),
                ),
              if (quality == '4K' || quality == '2K' || quality == 'FHD' || quality == '8K')
                Positioned(
                  top: 6,
                  right: 6,
                  child: _badge(quality),
                ),
              if (item.file.durationMs > 0)
                Positioned(
                  bottom: progress > 0.01 ? 8 : 6,
                  right: 6,
                  child: _badge(Formatters.duration(item.file.durationMs)),
                ),
              if (progress > 0.01)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 2.5,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _placeholder(MediaItemView item) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: cs.surfaceContainerHigh,
      child: Center(
        child: Icon(
          item.isVideo ? Icons.play_arrow_rounded : Icons.music_note_rounded,
          size: item.isVideo ? 26 : 22,
          color: cs.onSurfaceVariant.withValues(alpha: 0.65),
        ),
      ),
    );
  }
}
