import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/app_models.dart';
import '../../domain/models/audio_dsp_settings.dart';
import '../../domain/models/gesture_settings.dart';
import '../../domain/models/video_enhancement.dart';
import '../database/app_database.dart';
import '../platform/native_media_bridge.dart';

/// Rich view model combining MediaFiles row with optional metadata, thumbnail, progress, and favorite flag.
class MediaItemView {
  const MediaItemView({
    required this.file,
    this.metadata,
    this.thumbnailPath,
    this.progress,
    this.isFavorite = false,
  });

  final MediaFile file;
  final MediaMetadataData? metadata;
  final String? thumbnailPath;
  final PlaybackProgressData? progress;
  final bool isFavorite;

  bool get isVideo => file.mediaType == 'video';
  bool get isAudio => file.mediaType == 'audio';
  int get resumePositionMs => progress?.positionMs ?? 0;

  double get progressFraction {
    final total = file.durationMs > 0 ? file.durationMs : (progress?.durationMs ?? 0);
    if (total <= 0) return 0.0;
    return (resumePositionMs / total).clamp(0.0, 1.0);
  }

  MediaItemView copyWith({
    MediaFile? file,
    MediaMetadataData? metadata,
    String? thumbnailPath,
    PlaybackProgressData? progress,
    bool? isFavorite,
  }) {
    return MediaItemView(
      file: file ?? this.file,
      metadata: metadata ?? this.metadata,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      progress: progress ?? this.progress,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class FolderSummary {
  const FolderSummary({
    required this.folderPath,
    required this.folderName,
    required this.videoCount,
    required this.audioCount,
    required this.totalSizeBytes,
    this.isHidden = false,
    this.isExcluded = false,
    this.isPrivateVault = false,
  });

  final String folderPath;
  final String folderName;
  final int videoCount;
  final int audioCount;
  final int totalSizeBytes;
  final bool isHidden;
  final bool isExcluded;
  final bool isPrivateVault;

  int get totalCount => videoCount + audioCount;
}

class PlaylistSummary {
  const PlaylistSummary({
    required this.playlist,
    required this.itemCount,
    required this.items,
  });

  final Playlist playlist;
  final int itemCount;
  final List<MediaItemView> items;
}

class DuplicateGroup {
  const DuplicateGroup({
    required this.key,
    required this.reason,
    required this.items,
  });

  final String key;
  final String reason;
  final List<MediaItemView> items;
}

class MediaStats {
  const MediaStats({
    required this.videoCount,
    required this.audioCount,
    required this.totalBytes,
    required this.totalPlayCount,
    required this.playlistCount,
    required this.favoriteCount,
  });

  final int videoCount;
  final int audioCount;
  final int totalBytes;
  final int totalPlayCount;
  final int playlistCount;
  final int favoriteCount;
}

class MediaRepository {
  MediaRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<void> seedBuiltInEqPresetsIfEmpty() async {
    final existing = await _db.select(_db.equalizerPresets).get();
    if (existing.isNotEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.batch((batch) {
      for (final preset in EqPreset.builtIn) {
        batch.insert(
          _db.equalizerPresets,
          EqualizerPresetsCompanion.insert(
            name: preset.name,
            bandsJson: jsonEncode(preset.bands10),
            preampDb: const Value(0.0),
            isBuiltIn: const Value(true),
            updatedAtMs: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<List<MediaItemView>> _hydrate(List<MediaFile> files) async {
    if (files.isEmpty) return const [];
    final ids = files.map((f) => f.id).toList();
    final metas = await (_db.select(_db.mediaMetadata)
          ..where((t) => t.mediaId.isIn(ids)))
        .get();
    final thumbs = await (_db.select(_db.mediaThumbnails)
          ..where((t) => t.mediaId.isIn(ids)))
        .get();
    final progs = await (_db.select(_db.playbackProgress)
          ..where((t) => t.mediaId.isIn(ids)))
        .get();
    final favs = await (_db.select(_db.favorites)
          ..where((t) => t.mediaId.isIn(ids)))
        .get();

    final metaMap = {for (final m in metas) m.mediaId: m};
    final thumbMap = {for (final t in thumbs) t.mediaId: t.localPath};
    final progMap = {for (final p in progs) p.mediaId: p};
    final favSet = favs.map((f) => f.mediaId).toSet();

    return files
        .map((f) => MediaItemView(
              file: f,
              metadata: metaMap[f.id],
              thumbnailPath: thumbMap[f.id],
              progress: progMap[f.id],
              isFavorite: favSet.contains(f.id),
            ))
        .toList();
  }

  Future<Set<String>> _hiddenFolderPaths() async {
    final rows = await _db.select(_db.hiddenFolders).get();
    return rows.map((r) => r.folderPath).toSet();
  }

  Future<List<MediaItemView>> getMedia({
    String? mediaType,
    String? folderPath,
    String? formatFilter,
    String searchQuery = '',
    MediaSortOption sort = MediaSortOption.date,
    bool includePrivate = false,
    bool onlyPrivate = false,
    bool onlyDownloads = false,
    bool ascending = false,
  }) async {
    final hidden = includePrivate ? <String>{} : await _hiddenFolderPaths();
    final q = _db.select(_db.mediaFiles)..where((t) => t.isMissing.equals(false));

    if (mediaType != null) {
      q.where((t) => t.mediaType.equals(mediaType));
    }
    if (folderPath != null) {
      q.where((t) => t.folderPath.equals(folderPath));
    }
    if (formatFilter != null && formatFilter.isNotEmpty && formatFilter != 'All') {
      q.where((t) => t.format.equals(formatFilter.toLowerCase()));
    }
    if (onlyPrivate) {
      q.where((t) => t.isPrivate.equals(true));
    } else if (!includePrivate) {
      q.where((t) => t.isPrivate.equals(false));
    }
    if (onlyDownloads) {
      q.where((t) => t.isDownload.equals(true));
    }

    final order = ascending ? OrderingMode.asc : OrderingMode.desc;
    q.orderBy([
      (t) => switch (sort) {
            MediaSortOption.name => OrderingTerm(expression: t.fileName, mode: order),
            MediaSortOption.date => OrderingTerm(expression: t.dateModifiedMs, mode: order),
            MediaSortOption.duration => OrderingTerm(expression: t.durationMs, mode: order),
            MediaSortOption.size => OrderingTerm(expression: t.fileSize, mode: order),
          },
    ]);

    var rows = await q.get();
    if (!includePrivate && !onlyPrivate && hidden.isNotEmpty) {
      rows = rows.where((r) => !hidden.contains(r.folderPath)).toList();
    }
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      rows = rows
          .where((r) =>
              r.fileName.toLowerCase().contains(query) ||
              r.title.toLowerCase().contains(query) ||
              r.folderName.toLowerCase().contains(query))
          .toList();
    }
    return _hydrate(rows);
  }

  Future<MediaItemView?> getMediaById(int id) async {
    final row = await (_db.select(_db.mediaFiles)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final list = await _hydrate([row]);
    return list.isEmpty ? null : list.first;
  }

  Future<List<MediaItemView>> getRecentlyAdded({int limit = 20}) async {
    final hidden = await _hiddenFolderPaths();
    final rows = await (_db.select(_db.mediaFiles)
          ..where((t) => t.isPrivate.equals(false) & t.isMissing.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.dateAddedMs)])
          ..limit(limit * 2))
        .get();
    final visible = rows.where((r) => !hidden.contains(r.folderPath)).take(limit).toList();
    return _hydrate(visible);
  }

  Future<List<MediaItemView>> getContinueWatching({int limit = 12}) async {
    final progressRows = await (_db.select(_db.playbackProgress)
          ..where((t) => t.positionMs.isBiggerThanValue(2000))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMs)])
          ..limit(limit * 2))
        .get();
    if (progressRows.isEmpty) return const [];
    final ids = progressRows.map((p) => p.mediaId).toList();
    final files = await (_db.select(_db.mediaFiles)
          ..where((t) => t.id.isIn(ids) & t.isPrivate.equals(false) & t.isMissing.equals(false)))
        .get();
    final byId = {for (final f in files) f.id: f};
    final ordered = <MediaFile>[];
    for (final p in progressRows) {
      final f = byId[p.mediaId];
      if (f == null) continue;
      if (f.durationMs > 0 && p.positionMs >= f.durationMs * 0.96) continue;
      ordered.add(f);
      if (ordered.length >= limit) break;
    }
    return _hydrate(ordered);
  }

  Future<List<MediaItemView>> getHistory({int limit = 50}) async {
    final hist = await (_db.select(_db.playbackHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.playedAtMs)])
          ..limit(limit))
        .get();
    if (hist.isEmpty) return const [];
    final seen = <int>{};
    final uniqueIds = <int>[];
    for (final h in hist) {
      if (seen.add(h.mediaId)) uniqueIds.add(h.mediaId);
    }
    final files = await (_db.select(_db.mediaFiles)
          ..where((t) => t.id.isIn(uniqueIds) & t.isPrivate.equals(false)))
        .get();
    final byId = {for (final f in files) f.id: f};
    final ordered = [for (final id in uniqueIds) if (byId[id] != null) byId[id]!];
    return _hydrate(ordered);
  }

  Future<List<MediaItemView>> getFavorites() async {
    final favs = await (_db.select(_db.favorites)
          ..orderBy([(t) => OrderingTerm.desc(t.addedAtMs)]))
        .get();
    if (favs.isEmpty) return const [];
    final ids = favs.map((f) => f.mediaId).toList();
    final files = await (_db.select(_db.mediaFiles)
          ..where((t) =>
              t.id.isIn(ids) &
              t.isPrivate.equals(false) &
              t.isMissing.equals(false)))
        .get();
    return _hydrate(files);
  }

  Future<MediaItemView?> findMediaByUri(String uri) async {
    final trimmed = uri.trim();
    if (trimmed.isEmpty) return null;
    final row = await (_db.select(_db.mediaFiles)
          ..where((t) =>
              (t.uri.equals(trimmed) | t.contentUri.equals(trimmed)) &
              t.isPrivate.equals(false) &
              t.isMissing.equals(false))
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    final list = await _hydrate([row]);
    return list.isEmpty ? null : list.first;
  }

  /// Builds a transient, non-persisted MediaItemView for files opened via Android ACTION_VIEW.
  static MediaItemView buildExternalMediaItem(ExternalMediaPayload payload) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return MediaItemView(
      file: MediaFile(
        id: -1,
        externalId: 'external_${payload.uri.hashCode}',
        uri: payload.uri,
        contentUri: payload.uri.startsWith('content://') ? payload.uri : null,
        mediaType: payload.mediaType,
        fileName: payload.fileName,
        title: payload.title,
        format: payload.format,
        mimeType: payload.mimeType,
        folderPath: 'External',
        folderName: payload.folderName,
        fileSize: payload.fileSize,
        durationMs: payload.durationMs,
        width: payload.width,
        height: payload.height,
        dateModifiedMs: now,
        dateAddedMs: now,
        isPrivate: false,
        isDownload: false,
        isMissing: false,
      ),
    );
  }

  Future<bool> toggleFavorite(int mediaId) async {
    if (mediaId <= 0) return false;
    final existing = await (_db.select(_db.favorites)..where((t) => t.mediaId.equals(mediaId))).getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.favorites)..where((t) => t.mediaId.equals(mediaId))).go();
      return false;
    }
    await _db.into(_db.favorites).insert(
          FavoritesCompanion.insert(
            mediaId: Value(mediaId),
            addedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    return true;
  }

  Future<void> savePlaybackProgress({
    required int mediaId,
    required int positionMs,
    required int durationMs,
    double speed = 1.0,
    bool recordHistory = false,
  }) async {
    if (mediaId <= 0) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final prev = await (_db.select(_db.playbackProgress)..where((t) => t.mediaId.equals(mediaId))).getSingleOrNull();
    await _db.into(_db.playbackProgress).insertOnConflictUpdate(
          PlaybackProgressCompanion.insert(
            mediaId: Value(mediaId),
            positionMs: Value(positionMs),
            durationMs: Value(durationMs),
            playbackSpeed: Value(speed),
            updatedAtMs: now,
            playCount: Value((prev?.playCount ?? 0) + (recordHistory ? 1 : 0)),
          ),
        );
    if (recordHistory) {
      final media = await (_db.select(_db.mediaFiles)..where((t) => t.id.equals(mediaId))).getSingleOrNull();
      if (media != null && !media.isPrivate) {
        await _db.into(_db.playbackHistory).insert(
              PlaybackHistoryCompanion.insert(
                mediaId: mediaId,
                playedAtMs: now,
                playedDurationMs: Value(positionMs),
                completed: Value(durationMs > 0 && positionMs >= durationMs * 0.92),
              ),
            );
      }
    }
  }

  Future<void> clearHistory() => _db.delete(_db.playbackHistory).go();

  Future<void> saveThumbnail(int mediaId, String path, {String source = 'native'}) async {
    await _db.into(_db.mediaThumbnails).insertOnConflictUpdate(
          MediaThumbnailsCompanion.insert(
            mediaId: Value(mediaId),
            localPath: path,
            generatedAtMs: DateTime.now().millisecondsSinceEpoch,
            source: Value(source),
          ),
        );
  }

  Future<void> deleteThumbnail(int mediaId) async {
    await (_db.delete(_db.mediaThumbnails)..where((t) => t.mediaId.equals(mediaId))).go();
  }

  Future<void> clearAllThumbnails() async {
    await _db.delete(_db.mediaThumbnails).go();
  }

  Future<void> setMediaPrivate(List<int> mediaIds, bool isPrivate) async {
    if (mediaIds.isEmpty) return;
    await (_db.update(_db.mediaFiles)..where((t) => t.id.isIn(mediaIds)))
        .write(MediaFilesCompanion(isPrivate: Value(isPrivate)));
    if (isPrivate) {
      // Scrub viewing history so private items leave zero trace in public History.
      await (_db.delete(_db.playbackHistory)..where((t) => t.mediaId.isIn(mediaIds))).go();
    }
  }

  Future<void> renameMediaTitle(int mediaId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.mediaFiles)..where((t) => t.id.equals(mediaId))).write(
      MediaFilesCompanion(
        title: Value(trimmed.contains('.') ? trimmed.substring(0, trimmed.lastIndexOf('.')) : trimmed),
        fileName: Value(trimmed),
      ),
    );
  }

  Future<void> deleteMediaRows(List<int> mediaIds) async {
    if (mediaIds.isEmpty) return;
    await (_db.delete(_db.mediaFiles)..where((t) => t.id.isIn(mediaIds))).go();
  }

  Future<void> deleteMediaByExternalIds(List<String> externalIds) async {
    if (externalIds.isEmpty) return;
    await (_db.delete(_db.mediaFiles)..where((t) => t.externalId.isIn(externalIds))).go();
  }

  Future<List<DeletedItem>> getDeletedItems() async {
    return (_db.select(_db.deletedItems)..orderBy([(t) => OrderingTerm.desc(t.deletedAtMs)])).get();
  }

  Future<DeletedItem> recordDeletedItem({
    required MediaFile file,
    required String trashPath,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.into(_db.deletedItems).insert(
          DeletedItemsCompanion.insert(
            externalId: file.externalId,
            originalUri: file.uri,
            originalContentUri: Value(file.contentUri),
            trashPath: trashPath,
            mediaType: file.mediaType,
            fileName: file.fileName,
            title: file.title,
            format: file.format,
            mimeType: Value(file.mimeType),
            folderPath: file.folderPath,
            folderName: file.folderName,
            fileSize: Value(file.fileSize),
            durationMs: Value(file.durationMs),
            width: Value(file.width),
            height: Value(file.height),
            deletedAtMs: now,
          ),
        );
    await (_db.delete(_db.mediaFiles)..where((t) => t.id.equals(file.id))).go();
    return (_db.select(_db.deletedItems)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> removeDeletedItem(int id) async {
    await (_db.delete(_db.deletedItems)..where((t) => t.id.equals(id))).go();
  }

  Future<void> restoreDeletedItemRecord(DeletedItem item, String restoredPath) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await upsertScannedItems([
      NativeScanItem(
        externalId: item.externalId,
        uri: restoredPath,
        contentUri: restoredPath.startsWith('content://') ? restoredPath : null,
        mediaType: item.mediaType,
        fileName: item.fileName,
        title: item.title,
        format: item.format,
        mimeType: item.mimeType,
        folderPath: item.folderPath,
        folderName: item.folderName,
        fileSize: item.fileSize,
        durationMs: item.durationMs,
        width: item.width,
        height: item.height,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
    ]);
    await removeDeletedItem(item.id);
  }

  Future<List<FolderSummary>> getFolders({bool includeHidden = true}) async {
    final files = await (_db.select(_db.mediaFiles)..where((t) => t.isMissing.equals(false) & t.isPrivate.equals(false))).get();
    final hiddenRows = await _db.select(_db.hiddenFolders).get();
    final hiddenMap = {for (final h in hiddenRows) h.folderPath: h};

    final agg = <String, _FolderAcc>{};
    for (final f in files) {
      final acc = agg.putIfAbsent(f.folderPath, () => _FolderAcc(f.folderName));
      if (f.mediaType == 'video') {
        acc.videoCount++;
      } else {
        acc.audioCount++;
      }
      acc.totalSize += f.fileSize;
    }

    final summaries = <FolderSummary>[];
    for (final entry in agg.entries) {
      final h = hiddenMap[entry.key];
      final isHidden = h != null && h.reason == 'hidden';
      final isExcluded = h != null && h.reason == 'excluded';
      if (!includeHidden && h != null) continue;
      summaries.add(FolderSummary(
        folderPath: entry.key,
        folderName: entry.value.name,
        videoCount: entry.value.videoCount,
        audioCount: entry.value.audioCount,
        totalSizeBytes: entry.value.totalSize,
        isHidden: isHidden,
        isExcluded: isExcluded,
        isPrivateVault: h?.isPrivateVault ?? false,
      ));
    }
    summaries.sort((a, b) => a.folderName.toLowerCase().compareTo(b.folderName.toLowerCase()));
    return summaries;
  }

  Future<void> setFolderHidden(String folderPath, {required bool hidden, String reason = 'hidden'}) async {
    if (!hidden) {
      await (_db.delete(_db.hiddenFolders)..where((t) => t.folderPath.equals(folderPath))).go();
      return;
    }
    await _db.into(_db.hiddenFolders).insertOnConflictUpdate(
          HiddenFoldersCompanion.insert(
            folderPath: folderPath,
            reason: Value(reason),
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<List<DuplicateGroup>> findDuplicates() async {
    final items = await getMedia(includePrivate: false);
    final bySignature = <String, List<MediaItemView>>{};
    for (final item in items) {
      if (item.file.fileSize <= 0) continue;
      final sig = '${item.file.mediaType}:${item.file.fileSize}:${item.file.durationMs ~/ 1000}';
      bySignature.putIfAbsent(sig, () => []).add(item);
    }
    final groups = <DuplicateGroup>[];
    for (final entry in bySignature.entries) {
      if (entry.value.length > 1) {
        groups.add(DuplicateGroup(
          key: entry.key,
          reason: 'Identical size & duration',
          items: entry.value,
        ));
      }
    }
    return groups;
  }

  // Playlists CRUD
  Future<List<PlaylistSummary>> getPlaylists() async {
    final playlists = await (_db.select(_db.playlists)..orderBy([(t) => OrderingTerm.desc(t.updatedAtMs)])).get();
    final result = <PlaylistSummary>[];
    for (final p in playlists) {
      final rows = await (_db.select(_db.playlistItems)
            ..where((t) => t.playlistId.equals(p.id))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();
      final ids = rows.map((r) => r.mediaId).toList();
      final items = <MediaItemView>[];
      if (ids.isNotEmpty) {
        final files = await (_db.select(_db.mediaFiles)
              ..where((t) => t.id.isIn(ids) & t.isMissing.equals(false) & t.isPrivate.equals(false)))
            .get();
        final hydrated = await _hydrate(files);
        final byId = {for (final h in hydrated) h.file.id: h};
        for (final id in ids) {
          final v = byId[id];
          if (v != null) items.add(v);
        }
      }
      result.add(PlaylistSummary(playlist: p, itemCount: items.length, items: items));
    }
    return result;
  }

  Future<Playlist> createPlaylist(String name, {String description = ''}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final clientId = 'pl_${_uuid.v4()}';
    final id = await _db.into(_db.playlists).insert(
          PlaylistsCompanion.insert(
            clientId: clientId,
            name: name.trim(),
            description: Value(description.trim()),
            createdAtMs: now,
            updatedAtMs: now,
          ),
        );
    return (_db.select(_db.playlists)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> updatePlaylist(
    int playlistId, {
    required String name,
    String description = '',
  }) async {
    await (_db.update(_db.playlists)..where((t) => t.id.equals(playlistId))).write(
      PlaylistsCompanion(
        name: Value(name.trim()),
        description: Value(description.trim()),
        updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
        isDirtyForSync: const Value(true),
      ),
    );
  }

  Future<void> addItemsToPlaylist(int playlistId, List<int> mediaIds) async {
    final existing = await (_db.select(_db.playlistItems)..where((t) => t.playlistId.equals(playlistId))).get();
    final alreadyIn = existing.map((e) => e.mediaId).toSet();
    var nextIdx = existing.length;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.batch((batch) {
      for (final mediaId in mediaIds) {
        if (alreadyIn.contains(mediaId)) continue;
        batch.insert(
          _db.playlistItems,
          PlaylistItemsCompanion.insert(
            playlistId: playlistId,
            mediaId: mediaId,
            orderIndex: Value(nextIdx++),
            addedAtMs: now,
          ),
        );
      }
    });
    await (_db.update(_db.playlists)..where((t) => t.id.equals(playlistId))).write(
      PlaylistsCompanion(updatedAtMs: Value(now), isDirtyForSync: const Value(true)),
    );
  }

  Future<void> reorderPlaylistItems(int playlistId, List<int> orderedMediaIds) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (var i = 0; i < orderedMediaIds.length; i++) {
        await (_db.update(_db.playlistItems)
              ..where((t) => t.playlistId.equals(playlistId) & t.mediaId.equals(orderedMediaIds[i])))
            .write(PlaylistItemsCompanion(orderIndex: Value(i)));
      }
      await (_db.update(_db.playlists)..where((t) => t.id.equals(playlistId))).write(
        PlaylistsCompanion(updatedAtMs: Value(now), isDirtyForSync: const Value(true)),
      );
    });
  }

  Future<void> removeItemFromPlaylist(int playlistId, int mediaId) async {
    await (_db.delete(_db.playlistItems)
          ..where((t) => t.playlistId.equals(playlistId) & t.mediaId.equals(mediaId)))
        .go();
    await (_db.update(_db.playlists)..where((t) => t.id.equals(playlistId))).write(
      PlaylistsCompanion(
        updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
        isDirtyForSync: const Value(true),
      ),
    );
  }

  Future<void> deletePlaylist(int playlistId) async {
    await (_db.delete(_db.playlists)..where((t) => t.id.equals(playlistId))).go();
  }

  // Settings & EQ presets persistence
  Future<List<EqPreset>> getEqPresets() async {
    await seedBuiltInEqPresetsIfEmpty();
    final rows = await _db.select(_db.equalizerPresets).get();
    return rows.map((r) {
      final decoded = (jsonDecode(r.bandsJson) as List<dynamic>).map((e) => (e as num).toDouble()).toList();
      return EqPreset(
        name: r.name,
        bands10: decoded.length == 10 ? decoded : List<double>.filled(10, 0.0),
        isCustom: !r.isBuiltIn,
      );
    }).toList();
  }

  Future<void> saveCustomEqPreset(String name, List<double> bands10) async {
    final normalized = List<double>.generate(10, (i) => i < bands10.length ? bands10[i] : 0.0);
    await _db.into(_db.equalizerPresets).insertOnConflictUpdate(
          EqualizerPresetsCompanion.insert(
            name: name.trim(),
            bandsJson: jsonEncode(normalized),
            isBuiltIn: const Value(false),
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> deleteCustomEqPreset(String name) async {
    await (_db.delete(_db.equalizerPresets)
          ..where((t) => t.name.equals(name) & t.isBuiltIn.equals(false)))
        .go();
  }

  Future<VideoEnhancementSettings> loadVideoSettings({String scopeKey = 'global'}) async {
    final row = await (_db.select(_db.videoSettings)..where((t) => t.scopeKey.equals(scopeKey))).getSingleOrNull();
    if (row == null) return const VideoEnhancementSettings();
    try {
      return VideoEnhancementSettings.fromJson(jsonDecode(row.payloadJson) as Map<String, dynamic>);
    } catch (_) {
      return const VideoEnhancementSettings();
    }
  }

  Future<void> saveVideoSettings(VideoEnhancementSettings settings, {String scopeKey = 'global'}) async {
    await _db.into(_db.videoSettings).insertOnConflictUpdate(
          VideoSettingsCompanion.insert(
            scopeKey: scopeKey,
            payloadJson: settings.encode(),
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<AudioDspSettings> loadAudioSettings() async {
    final row = await (_db.select(_db.audioSettings)..where((t) => t.scopeKey.equals('global'))).getSingleOrNull();
    if (row == null) return const AudioDspSettings();
    try {
      return AudioDspSettings.fromJson(jsonDecode(row.payloadJson) as Map<String, dynamic>);
    } catch (_) {
      return const AudioDspSettings();
    }
  }

  Future<void> saveAudioSettings(AudioDspSettings settings) async {
    await _db.into(_db.audioSettings).insertOnConflictUpdate(
          AudioSettingsCompanion.insert(
            scopeKey: 'global',
            payloadJson: settings.encode(),
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<GestureSettings> loadGestureSettings() async {
    final row = await (_db.select(_db.videoSettings)..where((t) => t.scopeKey.equals('gestures'))).getSingleOrNull();
    if (row == null) return const GestureSettings();
    try {
      return GestureSettings.fromJson(jsonDecode(row.payloadJson) as Map<String, dynamic>);
    } catch (_) {
      return const GestureSettings();
    }
  }

  Future<void> saveGestureSettings(GestureSettings settings) async {
    await _db.into(_db.videoSettings).insertOnConflictUpdate(
          VideoSettingsCompanion.insert(
            scopeKey: 'gestures',
            payloadJson: settings.encode(),
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<MediaStats> getStats() async {
    final all = await (_db.select(_db.mediaFiles)..where((t) => t.isMissing.equals(false) & t.isPrivate.equals(false))).get();
    final progs = await _db.select(_db.playbackProgress).get();
    final playlists = await _db.select(_db.playlists).get();
    final favs = await _db.select(_db.favorites).get();

    var videos = 0;
    var audio = 0;
    var bytes = 0;
    for (final f in all) {
      if (f.mediaType == 'video') {
        videos++;
      } else {
        audio++;
      }
      bytes += f.fileSize;
    }
    final plays = progs.fold<int>(0, (sum, p) => sum + p.playCount);
    return MediaStats(
      videoCount: videos,
      audioCount: audio,
      totalBytes: bytes,
      totalPlayCount: plays,
      playlistCount: playlists.length,
      favoriteCount: favs.length,
    );
  }

  Future<ScanHistoryData?> getLastScan() async {
    final rows = await (_db.select(_db.scanHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.finishedAtMs)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> recordScanHistory({
    required int startedAtMs,
    required int finishedAtMs,
    required int videosFound,
    required int audioFound,
    required bool isPartialAccess,
    required List<InaccessibleLocation> inaccessible,
  }) async {
    await _db.into(_db.scanHistory).insert(
          ScanHistoryCompanion.insert(
            startedAtMs: startedAtMs,
            finishedAtMs: finishedAtMs,
            videosFound: Value(videosFound),
            audioFound: Value(audioFound),
            isPartialAccess: Value(isPartialAccess),
            inaccessibleJson: Value(
              jsonEncode(
                inaccessible
                    .map((e) => {'location': e.location, 'reason': e.reason})
                    .toList(),
              ),
            ),
          ),
        );
  }

  /// High-speed batched upsert from MediaStore/PhotoKit/SAF/FilePicker into Drift SQLite.
  /// Pre-fetches existing rows once inside a transaction, skips unchanged items on repeat scans,
  /// and executes inserts/updates/metadata writes in Drift batches.
  Future<void> upsertScannedItems(List<NativeScanItem> items) async {
    if (items.isEmpty) return;
    await _db.transaction(() async {
      final existingRows = await _db.select(_db.mediaFiles).get();
      final byExternalId = <String, MediaFile>{};
      final byUri = <String, MediaFile>{};
      for (final row in existingRows) {
        byExternalId[row.externalId] = row;
        if (row.uri.isNotEmpty) {
          byUri[row.uri] = row;
        }
      }

      final toInsert = <MediaFilesCompanion>[];
      final insertMetaByExtId = <String, NativeScanItem>{};
      final toUpdate = <(int, MediaFilesCompanion)>[];
      final metaToUpsert = <MediaMetadataCompanion>[];
      final seenExtIds = <String>{};

      for (final item in items) {
        if (item.externalId.isEmpty || !seenExtIds.add(item.externalId)) continue;
        final isDownload = item.folderPath.toLowerCase().contains('download');
        final existing = byExternalId[item.externalId] ??
            (item.uri.isNotEmpty ? byUri[item.uri] : null);

        if (existing == null) {
          toInsert.add(
            MediaFilesCompanion.insert(
              externalId: item.externalId,
              uri: item.uri,
              contentUri: Value(item.contentUri),
              mediaType: item.mediaType,
              fileName: item.fileName,
              title: item.title,
              format: item.format,
              mimeType: Value(item.mimeType),
              folderPath: item.folderPath,
              folderName: item.folderName,
              fileSize: Value(item.fileSize),
              durationMs: Value(item.durationMs),
              width: Value(item.width),
              height: Value(item.height),
              dateModifiedMs: Value(item.dateModifiedMs),
              dateAddedMs: Value(item.dateAddedMs),
              isDownload: Value(isDownload),
            ),
          );
          if (item.artist != null || item.album != null) {
            insertMetaByExtId[item.externalId] = item;
          }
          if (item.uri.isNotEmpty) {
            // Mark URI as seen so a later item with a different externalId won't double-insert.
            byUri.putIfAbsent(
              item.uri,
              () => MediaFile(
                id: -1,
                externalId: item.externalId,
                uri: item.uri,
                contentUri: item.contentUri,
                mediaType: item.mediaType,
                fileName: item.fileName,
                title: item.title,
                format: item.format,
                mimeType: item.mimeType,
                folderPath: item.folderPath,
                folderName: item.folderName,
                fileSize: item.fileSize,
                durationMs: item.durationMs,
                width: item.width,
                height: item.height,
                dateModifiedMs: item.dateModifiedMs,
                dateAddedMs: item.dateAddedMs,
                isPrivate: false,
                isDownload: isDownload,
                isMissing: false,
              ),
            );
          }
        } else if (existing.id > 0) {
          final nextDuration = item.durationMs > 0 ? item.durationMs : existing.durationMs;
          final nextWidth = item.width > 0 ? item.width : existing.width;
          final nextHeight = item.height > 0 ? item.height : existing.height;
          final unchanged = existing.uri == item.uri &&
              existing.contentUri == item.contentUri &&
              existing.fileSize == item.fileSize &&
              existing.durationMs == nextDuration &&
              existing.width == nextWidth &&
              existing.height == nextHeight &&
              existing.dateModifiedMs == item.dateModifiedMs &&
              !existing.isMissing;
          if (!unchanged) {
            toUpdate.add((
              existing.id,
              MediaFilesCompanion(
                uri: Value(item.uri),
                contentUri: Value(item.contentUri),
                fileSize: Value(item.fileSize),
                durationMs: Value(nextDuration),
                width: Value(nextWidth),
                height: Value(nextHeight),
                dateModifiedMs: Value(item.dateModifiedMs),
                isMissing: const Value(false),
              ),
            ));
          }
          if (item.artist != null || item.album != null) {
            metaToUpsert.add(
              MediaMetadataCompanion.insert(
                mediaId: Value(existing.id),
                artist: Value(item.artist),
                album: Value(item.album),
              ),
            );
          }
        }
      }

      if (toInsert.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(_db.mediaFiles, toInsert, mode: InsertMode.insertOrIgnore);
        });
      }

      if (toUpdate.isNotEmpty) {
        await _db.batch((batch) {
          for (final (id, companion) in toUpdate) {
            batch.update(_db.mediaFiles, companion, where: (t) => t.id.equals(id));
          }
        });
      }

      if (insertMetaByExtId.isNotEmpty) {
        final extIds = insertMetaByExtId.keys.toList();
        const chunkSize = 400;
        for (var i = 0; i < extIds.length; i += chunkSize) {
          final slice = extIds.skip(i).take(chunkSize).toList();
          final inserted = await (_db.select(_db.mediaFiles)
                ..where((t) => t.externalId.isIn(slice)))
              .get();
          for (final row in inserted) {
            final src = insertMetaByExtId[row.externalId];
            if (src != null) {
              metaToUpsert.add(
                MediaMetadataCompanion.insert(
                  mediaId: Value(row.id),
                  artist: Value(src.artist),
                  album: Value(src.album),
                ),
              );
            }
          }
        }
      }

      if (metaToUpsert.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.mediaMetadata, metaToUpsert);
        });
      }
    });
  }

  /// Inserts demo metadata entries ONLY when user explicitly taps "Load sample catalog"
  /// in an empty library (e.g., on an emulator without local media files).
  Future<void> seedDemoShowcaseIfRequested() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final demos = <NativeScanItem>[
      NativeScanItem(
        externalId: 'demo_vid_cinema',
        uri: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        mediaType: 'video',
        fileName: 'Big_Buck_Bunny_1080p.mp4',
        title: 'Big Buck Bunny (Demo)',
        format: 'mp4',
        mimeType: 'video/mp4',
        folderPath: 'Movies/Showcase',
        folderName: 'Showcase',
        fileSize: 158008374,
        durationMs: 596000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now - 3600000 * 5,
        dateAddedMs: now - 3600000 * 5,
      ),
      NativeScanItem(
        externalId: 'demo_vid_elephant',
        uri: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        mediaType: 'video',
        fileName: 'Elephants_Dream_4K_Ref.mkv',
        title: 'Elephants Dream (Demo)',
        format: 'mkv',
        mimeType: 'video/x-matroska',
        folderPath: 'Download',
        folderName: 'Download',
        fileSize: 412500000,
        durationMs: 653000,
        width: 3840,
        height: 2160,
        dateModifiedMs: now - 86400000,
        dateAddedMs: now - 86400000,
      ),
      NativeScanItem(
        externalId: 'demo_vid_sintel',
        uri: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
        mediaType: 'video',
        fileName: 'Sintel_Trailer_HDR.mov',
        title: 'Sintel Trailer (Demo)',
        format: 'mov',
        mimeType: 'video/quicktime',
        folderPath: 'DCIM/Camera',
        folderName: 'Camera',
        fileSize: 98200000,
        durationMs: 888000,
        width: 2560,
        height: 1440,
        dateModifiedMs: now - 86400000 * 2,
        dateAddedMs: now - 86400000 * 2,
      ),
      NativeScanItem(
        externalId: 'demo_aud_midnight',
        uri: '',
        mediaType: 'audio',
        fileName: 'Midnight_Synthwave.flac',
        title: 'Midnight Synthwave (Sample)',
        format: 'flac',
        mimeType: 'audio/flac',
        folderPath: 'Music/Synthwave',
        folderName: 'Synthwave',
        fileSize: 38400000,
        durationMs: 248000,
        width: 0,
        height: 0,
        dateModifiedMs: now - 7200000,
        dateAddedMs: now - 7200000,
        artist: 'Vid4.org Audio Lab',
        album: 'AMOLED Sessions',
      ),
      NativeScanItem(
        externalId: 'demo_aud_acoustic',
        uri: '',
        mediaType: 'audio',
        fileName: 'Acoustic_Horizon.m4a',
        title: 'Acoustic Horizon (Sample)',
        format: 'm4a',
        mimeType: 'audio/mp4',
        folderPath: 'Music/Acoustic',
        folderName: 'Acoustic',
        fileSize: 11200000,
        durationMs: 214000,
        width: 0,
        height: 0,
        dateModifiedMs: now - 18000000,
        dateAddedMs: now - 18000000,
        artist: 'Elena Voss',
        album: 'Quiet Frequencies',
      ),
      NativeScanItem(
        externalId: 'demo_aud_opus',
        uri: '',
        mediaType: 'audio',
        fileName: 'Sub_Bass_Reference.opus',
        title: 'Sub Bass Reference (Sample)',
        format: 'opus',
        mimeType: 'audio/opus',
        folderPath: 'Recordings',
        folderName: 'Recordings',
        fileSize: 7850000,
        durationMs: 185000,
        width: 0,
        height: 0,
        dateModifiedMs: now - 86400000 * 3,
        dateAddedMs: now - 86400000 * 3,
        artist: 'DSP Calibration',
        album: 'Studio Tests',
      ),
    ];
    await upsertScannedItems(demos);
    final items = await getMedia();
    final synth = items.where((i) => i.file.externalId == 'demo_aud_midnight').firstOrNull;
    if (synth != null) {
      await _db.into(_db.mediaMetadata).insertOnConflictUpdate(
            MediaMetadataCompanion.insert(
              mediaId: Value(synth.file.id),
              artist: const Value('Vid4.org Audio Lab'),
              album: const Value('AMOLED Sessions'),
              audioCodec: const Value('FLAC 24-bit'),
              sampleRateHz: const Value(96000),
              audioChannels: const Value(2),
              lyricsLrc: const Value(
                '[00:00.00]Tuning deep into the midnight wave\n'
                '[00:06.50]Electric violet lights along the frame\n'
                '[00:13.00]Zero latency across the open space\n'
                '[00:20.00]Pure offline sound with every bass embrace\n'
                '[00:28.00]Feel the clarity rise through every band\n'
                '[00:36.00]Mastered for the silence close at hand',
              ),
            ),
          );
    }
    final firstVid = items.where((i) => i.file.externalId == 'demo_vid_cinema').firstOrNull;
    if (firstVid != null) {
      await savePlaybackProgress(
        mediaId: firstVid.file.id,
        positionMs: 142000,
        durationMs: firstVid.file.durationMs,
        recordHistory: true,
      );
    }
  }
}

class _FolderAcc {
  _FolderAcc(this.name);
  final String name;
  int videoCount = 0;
  int audioCount = 0;
  int totalSize = 0;
}
