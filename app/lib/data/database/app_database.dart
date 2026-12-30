import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// 1. Core indexed media files table
@TableIndex(name: 'idx_media_files_type', columns: {#mediaType})
@TableIndex(name: 'idx_media_files_folder', columns: {#folderPath})
class MediaFiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get externalId => text().unique()();
  TextColumn get uri => text()();
  TextColumn get contentUri => text().nullable()();
  TextColumn get mediaType => text()(); // 'video' | 'audio'
  TextColumn get fileName => text()();
  TextColumn get title => text()();
  TextColumn get format => text()();
  TextColumn get mimeType => text().withDefault(const Constant(''))();
  TextColumn get folderPath => text()();
  TextColumn get folderName => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get width => integer().withDefault(const Constant(0))();
  IntColumn get height => integer().withDefault(const Constant(0))();
  IntColumn get dateModifiedMs => integer().withDefault(const Constant(0))();
  IntColumn get dateAddedMs => integer().withDefault(const Constant(0))();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();
  BoolColumn get isDownload => boolean().withDefault(const Constant(false))();
  BoolColumn get isMissing => boolean().withDefault(const Constant(false))();
}

/// 2. Extended codec/tag metadata for videos and audio tracks
class MediaMetadata extends Table {
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get artist => text().nullable()();
  TextColumn get album => text().nullable()();
  TextColumn get genre => text().nullable()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get year => integer().nullable()();
  TextColumn get videoCodec => text().nullable()();
  TextColumn get audioCodec => text().nullable()();
  IntColumn get bitrateBps => integer().nullable()();
  RealColumn get frameRate => real().nullable()();
  IntColumn get sampleRateHz => integer().nullable()();
  IntColumn get audioChannels => integer().nullable()();
  TextColumn get lyricsLrc => text().nullable()();

  @override
  Set<Column> get primaryKey => {mediaId};
}

/// 3. Cached thumbnail / album art paths
class MediaThumbnails extends Table {
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get localPath => text()();
  IntColumn get generatedAtMs => integer()();
  TextColumn get source => text().withDefault(const Constant('native'))();

  @override
  Set<Column> get primaryKey => {mediaId};
}

/// 4. Playback history log
class PlaybackHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get playedAtMs => integer()();
  IntColumn get playedDurationMs => integer().withDefault(const Constant(0))();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}

/// 5. Resume position per media file
class PlaybackProgress extends Table {
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get positionMs => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  RealColumn get playbackSpeed => real().withDefault(const Constant(1.0))();
  IntColumn get updatedAtMs => integer()();
  IntColumn get playCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {mediaId};
}

/// 6. Custom playlists
class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clientId => text().unique()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  BoolColumn get isDirtyForSync => boolean().withDefault(const Constant(true))();
}

/// 7. Playlist membership rows
class PlaylistItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId => integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  IntColumn get addedAtMs => integer()();
}

/// 8. Favorites
class Favorites extends Table {
  IntColumn get mediaId => integer().references(MediaFiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get addedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {mediaId};
}

/// 9. Hidden & excluded folders
class HiddenFolders extends Table {
  TextColumn get folderPath => text()();
  TextColumn get reason => text().withDefault(const Constant('hidden'))(); // 'hidden' | 'excluded'
  BoolColumn get isPrivateVault => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column> get primaryKey => {folderPath};
}

/// 10. Saved custom equalizer presets
class EqualizerPresets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get bandsJson => text()();
  RealColumn get preampDb => real().withDefault(const Constant(0.0))();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAtMs => integer()();
}

/// 11. Video rendering & enhancement settings (global or per-media key)
class VideoSettings extends Table {
  TextColumn get scopeKey => text()(); // 'global' or 'media:<id>'
  TextColumn get payloadJson => text()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {scopeKey};
}

/// 12. Audio DSP & playback settings (global or per-device key)
class AudioSettings extends Table {
  TextColumn get scopeKey => text()(); // 'global'
  TextColumn get payloadJson => text()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {scopeKey};
}

/// 13. Media scanner audit history
class ScanHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startedAtMs => integer()();
  IntColumn get finishedAtMs => integer()();
  IntColumn get videosFound => integer().withDefault(const Constant(0))();
  IntColumn get audioFound => integer().withDefault(const Constant(0))();
  BoolColumn get isPartialAccess => boolean().withDefault(const Constant(false))();
  TextColumn get inaccessibleJson => text().withDefault(const Constant('[]'))();
}

/// 14. Recently Deleted / Recycle Bin entries for real file Undo & Restore
class DeletedItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get externalId => text()();
  TextColumn get originalUri => text()();
  TextColumn get originalContentUri => text().nullable()();
  TextColumn get trashPath => text()();
  TextColumn get mediaType => text()(); // 'video' | 'audio'
  TextColumn get fileName => text()();
  TextColumn get title => text()();
  TextColumn get format => text()();
  TextColumn get mimeType => text().withDefault(const Constant(''))();
  TextColumn get folderPath => text()();
  TextColumn get folderName => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get width => integer().withDefault(const Constant(0))();
  IntColumn get height => integer().withDefault(const Constant(0))();
  IntColumn get deletedAtMs => integer()();
}

@DriftDatabase(
  tables: [
    MediaFiles,
    MediaMetadata,
    MediaThumbnails,
    PlaybackHistory,
    PlaybackProgress,
    Playlists,
    PlaylistItems,
    Favorites,
    HiddenFolders,
    EqualizerPresets,
    VideoSettings,
    AudioSettings,
    ScanHistory,
    DeletedItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(deletedItems);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          try {
            await customStatement('PRAGMA journal_mode = WAL');
            await customStatement('PRAGMA synchronous = NORMAL');
          } catch (_) {}
          try {
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_media_files_uri ON media_files (uri)',
            );
          } catch (_) {}
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      // Use Application Support directory so iOS UIFileSharingEnabled never exposes SQLite metadata.
      final supportDir = await getApplicationSupportDirectory();
      await supportDir.create(recursive: true);
      final target = File(p.join(supportDir.path, 'vid4_player.sqlite'));

      if (!await target.exists()) {
        try {
          final docsDir = await getApplicationDocumentsDirectory();
          final legacy = File(p.join(docsDir.path, 'vid4_player.sqlite'));
          if (await legacy.exists()) {
            await legacy.rename(target.path);
            for (final suffix in ['-wal', '-shm']) {
              final sidecar = File('${legacy.path}$suffix');
              if (await sidecar.exists()) {
                await sidecar.rename('${target.path}$suffix');
              }
            }
          }
        } catch (_) {}
      }

      return NativeDatabase.createInBackground(target);
    });
  }
}
