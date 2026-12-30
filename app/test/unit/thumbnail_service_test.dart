import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/data/services/thumbnail_service.dart';

class _FakeThumbBridge extends NativeMediaBridge {
  final List<Map<String, dynamic>> calls = [];
  String? Function(String uri, String mediaType, String? fallbackPath, int durationMs, bool force)?
      handler;

  @override
  Future<String?> generateThumbnail(
    String uri,
    String mediaType, {
    String? fallbackPath,
    int durationMs = 0,
    bool force = false,
  }) async {
    calls.add({
      'uri': uri,
      'mediaType': mediaType,
      'fallbackPath': fallbackPath,
      'durationMs': durationMs,
      'force': force,
    });
    return handler?.call(uri, mediaType, fallbackPath, durationMs, force);
  }
}

void main() {
  late AppDatabase db;
  late MediaRepository repo;
  late Directory tempDir;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = MediaRepository(db);
    tempDir = await Directory.systemTemp.createTemp('vid4_thumb_test_');
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<MediaItemView> seedVideo({String extId = 'vid_100'}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await repo.upsertScannedItems([
      NativeScanItem(
        externalId: extId,
        uri: '/storage/Movies/clip.mkv',
        contentUri: 'content://media/external/video/media/100',
        mediaType: 'video',
        fileName: 'clip.mkv',
        title: 'clip',
        format: 'mkv',
        mimeType: 'video/x-matroska',
        folderPath: '/storage/Movies',
        folderName: 'Movies',
        fileSize: 2048000,
        durationMs: 12000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
    ]);
    final videos = await repo.getMedia(mediaType: 'video');
    return videos.firstWhere((v) => v.file.externalId == extId);
  }

  test('regenerates stale missing thumbnail and passes dual URI + duration fallback', () async {
    final item = await seedVideo();
    await repo.saveThumbnail(item.file.id, '${tempDir.path}/deleted.jpg');
    final staleView = (await repo.getMedia(mediaType: 'video')).first;

    final freshFile = File('${tempDir.path}/fresh.jpg');
    await freshFile.writeAsBytes(List<int>.filled(256, 42));

    final bridge = _FakeThumbBridge()
      ..handler = (_, _, _, _, _) => freshFile.path;
    final resolved = <int, String>{};
    final svc = ThumbnailService(
      bridge,
      repo,
      onResolved: (id, path) => resolved[id] = path,
    );

    final out = await svc.ensureThumbnail(staleView);
    expect(out, freshFile.path);
    expect(resolved[item.file.id], freshFile.path);
    expect(bridge.calls, hasLength(1));
    expect(bridge.calls.first['uri'], 'content://media/external/video/media/100');
    expect(bridge.calls.first['fallbackPath'], '/storage/Movies/clip.mkv');
    expect(bridge.calls.first['durationMs'], 12000);

    final reloaded = (await repo.getMedia(mediaType: 'video')).first;
    expect(reloaded.thumbnailPath, freshFile.path);
  });

  test('deduplicates requests, memoizes failures, and resets on clearAllThumbnails', () async {
    final item = await seedVideo(extId: 'vid_101');
    final bridge = _FakeThumbBridge()..handler = (_, _, _, _, _) => null;
    final resolved = <int, String>{};
    final svc = ThumbnailService(
      bridge,
      repo,
      onResolved: (id, path) => resolved[id] = path,
    );

    svc.requestThumbnail(item);
    svc.requestThumbnail(item);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bridge.calls, hasLength(1));

    // Subsequent normal request skips memoized failure.
    svc.requestThumbnail(item);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bridge.calls, hasLength(1));

    // Clearing DB rows and session cache lets generation retry and succeed.
    final freshFile = File('${tempDir.path}/retry_ok.jpg');
    await freshFile.writeAsBytes(List<int>.filled(256, 7));
    bridge.handler = (_, _, _, _, _) => freshFile.path;
    await repo.clearAllThumbnails();
    svc.clearSessionCache();

    svc.requestThumbnail(item);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bridge.calls, hasLength(2));
    expect(resolved[item.file.id], freshFile.path);
  });
}
