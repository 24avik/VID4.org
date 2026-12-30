import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('ExternalMediaPayload.fromMap parses valid video/audio and rejects invalid maps', () {
    final video = ExternalMediaPayload.fromMap({
      'uri': 'content://com.whatsapp.provider.media/item/clip.mp4',
      'mediaType': 'video',
      'fileName': 'clip.mp4',
      'title': 'clip',
      'format': 'MP4',
      'mimeType': 'video/mp4',
      'fileSize': 4096,
      'folderName': 'WhatsApp',
    });
    expect(video, isNotNull);
    expect(video!.isVideo, isTrue);
    expect(video.format, 'mp4');
    expect(video.folderName, 'WhatsApp');

    final audio = ExternalMediaPayload.fromMap({
      'uri': '/storage/emulated/0/Music/song.flac',
      'mediaType': 'audio',
    });
    expect(audio, isNotNull);
    expect(audio!.isVideo, isFalse);
    expect(audio.fileName, 'Media File');
    expect(audio.folderName, 'External');

    expect(ExternalMediaPayload.fromMap(null), isNull);
    expect(ExternalMediaPayload.fromMap({'uri': '', 'mediaType': 'video'}), isNull);
    expect(ExternalMediaPayload.fromMap({'uri': '/tmp/doc.pdf', 'mediaType': 'document'}), isNull);
  });

  test('buildExternalMediaItem creates transient non-private item', () {
    const contentPayload = ExternalMediaPayload(
      uri: 'content://media/external/video/media/42',
      mediaType: 'video',
      fileName: 'sample.mkv',
      title: 'sample',
      format: 'mkv',
    );
    final contentItem = MediaRepository.buildExternalMediaItem(contentPayload);
    expect(contentItem.file.id, -1);
    expect(contentItem.file.contentUri, contentPayload.uri);
    expect(contentItem.file.isPrivate, isFalse);

    const filePayload = ExternalMediaPayload(
      uri: '/storage/emulated/0/Download/track.mp3',
      mediaType: 'audio',
      fileName: 'track.mp3',
      title: 'track',
      format: 'mp3',
    );
    final fileItem = MediaRepository.buildExternalMediaItem(filePayload);
    expect(fileItem.file.id, -1);
    expect(fileItem.file.contentUri, isNull);
    expect(fileItem.isAudio, isTrue);
  });

  test('findMediaByUri matches indexed non-private media and hides private vault rows', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await repo.upsertScannedItems([
      NativeScanItem(
        externalId: 'pub_1',
        uri: '/storage/emulated/0/Movies/holiday.mp4',
        contentUri: 'content://media/external/video/media/100',
        mediaType: 'video',
        fileName: 'holiday.mp4',
        title: 'Holiday',
        format: 'mp4',
        mimeType: 'video/mp4',
        folderPath: '/storage/emulated/0/Movies',
        folderName: 'Movies',
        fileSize: 2048,
        durationMs: 12000,
        width: 1280,
        height: 720,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
      NativeScanItem(
        externalId: 'priv_1',
        uri: '/storage/emulated/0/Movies/secret.mp4',
        mediaType: 'video',
        fileName: 'secret.mp4',
        title: 'Secret',
        format: 'mp4',
        mimeType: 'video/mp4',
        folderPath: '/storage/emulated/0/Movies',
        folderName: 'Movies',
        fileSize: 1024,
        durationMs: 5000,
        width: 1280,
        height: 720,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
    ]);

    await (db.update(db.mediaFiles)..where((t) => t.externalId.equals('priv_1')))
        .write(const MediaFilesCompanion(isPrivate: Value(true)));

    final byPath = await repo.findMediaByUri('/storage/emulated/0/Movies/holiday.mp4');
    expect(byPath?.file.title, 'Holiday');

    final byContent = await repo.findMediaByUri('content://media/external/video/media/100');
    expect(byContent?.file.title, 'Holiday');

    final privateLookup = await repo.findMediaByUri('/storage/emulated/0/Movies/secret.mp4');
    expect(privateLookup, isNull);

    // Transient external IDs (<= 0) must safely no-op without foreign key errors.
    expect(await repo.toggleFavorite(-1), isFalse);
    await repo.savePlaybackProgress(
      mediaId: -1,
      positionMs: 5000,
      durationMs: 10000,
      recordHistory: true,
    );
  });

  test('NativeMediaBridge dispatches onMediaAction and onExternalMedia without clobbering', () async {
    final bridge = NativeMediaBridge();
    String? seenAction;
    ExternalMediaPayload? seenExternal;

    bridge.setMediaActionHandler((action, _, _) {
      seenAction = action;
    });
    bridge.setExternalMediaHandler((payload) {
      seenExternal = payload;
    });

    const codec = StandardMethodCodec();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    await messenger.handlePlatformMessage(
      'org.vid4/native_media',
      codec.encodeMethodCall(const MethodCall('onMediaAction', {
        'action': 'pause',
        'mediaKind': 'audio',
      })),
      (_) {},
    );
    await messenger.handlePlatformMessage(
      'org.vid4/native_media',
      codec.encodeMethodCall(const MethodCall('onExternalMedia', {
        'uri': '/storage/emulated/0/Download/song.mp3',
        'mediaType': 'audio',
        'fileName': 'song.mp3',
        'title': 'song',
        'format': 'mp3',
      })),
      (_) {},
    );

    expect(seenAction, 'pause');
    expect(seenExternal?.uri, '/storage/emulated/0/Download/song.mp3');
  });
}
