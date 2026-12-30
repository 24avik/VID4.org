import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../platform/native_media_bridge.dart';
import '../repositories/media_repository.dart';

/// Reactive, bounded-concurrency thumbnail & album art generator.
///
/// Key guarantees:
/// - Validates cached disk paths exist and are non-empty (>128 bytes); regenerates stale rows.
/// - Deduplicates in-flight & queued requests and caps native decoding at [maxConcurrency].
/// - Pushes resolved paths immediately via [onResolved] so only the matching thumbnail rebuilds.
/// - Passes both contentUri and local filePath fallback plus durationMs to native extraction.
class ThumbnailService {
  ThumbnailService(
    this._bridge,
    this._repo, {
    this.onResolved,
    this.maxConcurrency = 2,
  });

  final NativeMediaBridge _bridge;
  final MediaRepository _repo;
  final void Function(int mediaId, String path)? onResolved;
  final int maxConcurrency;

  final Set<int> _inFlight = {};
  final Set<int> _queuedIds = {};
  final Set<int> _failedIds = {};
  final Queue<_ThumbJob> _queue = Queue<_ThumbJob>();
  int _activeCount = 0;

  static const int _minValidBytes = 128;

  /// Enqueues an on-demand thumbnail lookup/generation for a visible [MediaItemView].
  void requestThumbnail(MediaItemView item, {bool forceRegenerate = false}) {
    final id = item.file.id;
    if (item.file.uri.isEmpty || item.file.uri.startsWith('http')) return;
    if (!forceRegenerate && _failedIds.contains(id)) return;
    if (_inFlight.contains(id) || _queuedIds.contains(id)) return;

    if (forceRegenerate) {
      _failedIds.remove(id);
    }
    _queuedIds.add(id);
    _queue.addLast(_ThumbJob(item: item, force: forceRegenerate));
    _pump();
  }

  Future<String?> ensureThumbnail(MediaItemView item, {bool forceRegenerate = false}) async {
    final id = item.file.id;
    if (item.file.uri.isEmpty || item.file.uri.startsWith('http')) return null;

    final existing = item.thumbnailPath;
    if (!forceRegenerate && existing != null && existing.isNotEmpty) {
      final ok = await _isValidFile(existing);
      if (ok) {
        onResolved?.call(id, existing);
        return existing;
      }
      await _repo.deleteThumbnail(id);
      _evictImage(existing);
    }

    if (!_inFlight.add(id)) return null;
    try {
      final contentUri = item.file.contentUri;
      final fileUri = item.file.uri;
      final primary = (contentUri != null && contentUri.isNotEmpty) ? contentUri : fileUri;
      final fallback = primary == fileUri ? contentUri : fileUri;

      final generated = await _bridge.generateThumbnail(
        primary,
        item.file.mediaType,
        fallbackPath: fallback,
        durationMs: item.file.durationMs,
        force: forceRegenerate,
      );
      if (generated != null && generated.isNotEmpty && await _isValidFile(generated)) {
        _failedIds.remove(id);
        await _repo.saveThumbnail(id, generated);
        if (forceRegenerate) {
          _evictImage(generated);
        }
        onResolved?.call(id, generated);
        return generated;
      }
      _failedIds.add(id);
      return null;
    } catch (_) {
      _failedIds.add(id);
      return null;
    } finally {
      _inFlight.remove(id);
    }
  }

  /// Processes un-cached thumbnails in small batches off the UI thread.
  Future<void> warmThumbnails(List<MediaItemView> items, {int batchSize = 2}) async {
    final pending = items
        .where((i) =>
            !_failedIds.contains(i.file.id) &&
            i.file.uri.isNotEmpty &&
            !i.file.uri.startsWith('http'))
        .toList();
    for (var i = 0; i < pending.length; i += batchSize) {
      final slice = pending.skip(i).take(batchSize).toList();
      await Future.wait(slice.map(ensureThumbnail));
    }
  }

  void _pump() {
    while (_activeCount < maxConcurrency && _queue.isNotEmpty) {
      // Serve most-recently-mounted visible items first so fast scrolling feels instant.
      final job = _queue.removeLast();
      final id = job.item.file.id;
      _queuedIds.remove(id);
      _activeCount++;
      unawaited(
        ensureThumbnail(job.item, forceRegenerate: job.force).whenComplete(() {
          _activeCount--;
          _pump();
        }),
      );
    }
  }

  void resetFailures() {
    _failedIds.clear();
  }

  void clearSessionCache() {
    _queue.clear();
    _queuedIds.clear();
    _failedIds.clear();
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }

  Future<bool> _isValidFile(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return false;
      final len = await file.length();
      return len > _minValidBytes;
    } catch (_) {
      return false;
    }
  }

  void _evictImage(String path) {
    try {
      FileImage(File(path)).evict();
    } catch (_) {}
  }
}

class _ThumbJob {
  const _ThumbJob({required this.item, required this.force});

  final MediaItemView item;
  final bool force;
}
