import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/data/services/backup_service.dart';
import 'package:vid4_player/domain/models/audio_dsp_settings.dart';
import 'package:vid4_player/domain/models/video_enhancement.dart';

void main() {
  late AppDatabase db;
  late MediaRepository repo;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MediaRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('indexes media, tracks progress/history, favorites, playlists, and duplicates', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await repo.upsertScannedItems([
      NativeScanItem(
        externalId: 'vid_1',
        uri: '/storage/Movies/sample_a.mkv',
        mediaType: 'video',
        fileName: 'sample_a.mkv',
        title: 'Sample A',
        format: 'mkv',
        mimeType: 'video/x-matroska',
        folderPath: '/storage/Movies',
        folderName: 'Movies',
        fileSize: 1200000,
        durationMs: 90000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
      NativeScanItem(
        externalId: 'vid_dup',
        uri: '/storage/Download/sample_a_copy.mkv',
        mediaType: 'video',
        fileName: 'sample_a_copy.mkv',
        title: 'Sample A Copy',
        format: 'mkv',
        mimeType: 'video/x-matroska',
        folderPath: '/storage/Download',
        folderName: 'Download',
        fileSize: 1200000,
        durationMs: 90000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now - 1000,
        dateAddedMs: now - 1000,
      ),
      NativeScanItem(
        externalId: 'aud_1',
        uri: '/storage/Music/track.flac',
        mediaType: 'audio',
        fileName: 'track.flac',
        title: 'Lossless Track',
        format: 'flac',
        mimeType: 'audio/flac',
        folderPath: '/storage/Music',
        folderName: 'Music',
        fileSize: 28000000,
        durationMs: 240000,
        width: 0,
        height: 0,
        dateModifiedMs: now,
        dateAddedMs: now,
        artist: 'Test Artist',
        album: 'Test Album',
      ),
    ]);

    final videos = await repo.getMedia(mediaType: 'video');
    expect(videos.length, 2);

    final dups = await repo.findDuplicates();
    expect(dups.length, 1);
    expect(dups.first.items.length, 2);

    final firstVideo = videos.first;
    await repo.savePlaybackProgress(
      mediaId: firstVideo.file.id,
      positionMs: 35000,
      durationMs: 90000,
      recordHistory: true,
    );

    final cont = await repo.getContinueWatching();
    expect(cont.length, 1);
    expect(cont.first.resumePositionMs, 35000);

    final history = await repo.getHistory();
    expect(history.length, 1);

    final favOn = await repo.toggleFavorite(firstVideo.file.id);
    expect(favOn, isTrue);
    expect((await repo.getFavorites()).length, 1);

    final playlist = await repo.createPlaylist('Favorites Mix');
    await repo.addItemsToPlaylist(playlist.id, [firstVideo.file.id]);
    final playlists = await repo.getPlaylists();
    expect(playlists.length, 1);
    expect(playlists.first.itemCount, 1);

    // Hide folder excludes it from visible video query
    await repo.setFolderHidden('/storage/Download', hidden: true);
    expect((await repo.getMedia(mediaType: 'video')).length, 1);

    // Private vault isolation
    await repo.setMediaPrivate([firstVideo.file.id], true);
    expect((await repo.getMedia(mediaType: 'video')).length, 0);
    expect((await repo.getMedia(onlyPrivate: true)).length, 1);
  });

  test('persists video settings, audio DSP, custom EQ presets, and exports/imports backups', () async {
    await repo.seedBuiltInEqPresetsIfEmpty();
    final builtIn = await repo.getEqPresets();
    expect(builtIn.length, EqPreset.builtIn.length);

    await repo.saveCustomEqPreset('Studio Punch', [4, 3, 1, 0, -1, 1, 2, 3, 3, 2]);
    await repo.saveVideoSettings(VideoEnhancementSettings.preset(VideoEnhancementMode.cinema));
    await repo.saveAudioSettings(const AudioDspSettings(activePreset: 'Studio Punch', bassBoost: 0.4));

    final backup = BackupService(repo);
    final snap = await backup.exportSnapshot();
    expect((snap['customEqPresets'] as List).length, 1);

    final freshDb = AppDatabase(NativeDatabase.memory());
    final freshRepo = MediaRepository(freshDb);
    final restored = await BackupService(freshRepo).importSnapshot(snap);
    expect(restored, greaterThanOrEqualTo(3));
    expect((await freshRepo.loadVideoSettings()).mode, VideoEnhancementMode.cinema);
    expect((await freshRepo.loadAudioSettings()).activePreset, 'Studio Punch');
    await freshDb.close();
  });
}
