import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/features/player_audio/audio_player_screen.dart';
import 'package:vid4_player/features/widgets/dynamic_island_sheet.dart';
import 'package:vid4_player/state/app_providers.dart';
import 'package:vid4_player/state/audio_player_controller.dart';

class _FakeAudioNotifier extends AudioPlaybackNotifier {
  final List<Duration> seeks = [];

  @override
  ActiveAudioState build() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return ActiveAudioState(
      current: MediaItemViewStub.sample(now),
      isPlaying: true,
      position: const Duration(seconds: 20),
      duration: const Duration(seconds: 200),
      visualizerBars: List<double>.filled(24, 0.3),
    );
  }

  @override
  Future<void> seek(Duration target) async {
    seeks.add(target);
    state = state.copyWith(position: target);
  }
}

class MediaItemViewStub {
  static MediaItemView sample(int now) => MediaItemView(
        file: MediaFile(
          id: 1,
          externalId: 'track_1',
          uri: '/storage/Music/song.mp3',
          mediaType: 'audio',
          fileName: 'song.mp3',
          title: 'Smooth Track',
          format: 'mp3',
          mimeType: 'audio/mpeg',
          folderPath: '/storage/Music',
          folderName: 'Music',
          fileSize: 4096,
          durationMs: 200000,
          width: 0,
          height: 0,
          dateModifiedMs: now,
          dateAddedMs: now,
          isPrivate: false,
          isDownload: false,
          isMissing: false,
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('AudioPlayerScreen defers seek until drag release to prevent jitter', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final fakeAudio = _FakeAudioNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          audioPlaybackProvider.overrideWith(() => fakeAudio),
        ],
        child: const MaterialApp(home: AudioPlayerScreen()),
      ),
    );
    await tester.pump();

    final sliderFinder = find.byType(Slider);
    expect(sliderFinder, findsOneWidget);

    final rect = tester.getRect(sliderFinder);
    final gesture = await tester.startGesture(Offset(rect.left + rect.width * 0.15, rect.center.dy));
    await gesture.moveTo(Offset(rect.left + rect.width * 0.45, rect.center.dy));
    await tester.pump();
    await gesture.moveTo(Offset(rect.left + rect.width * 0.72, rect.center.dy));
    await tester.pump();

    // Must NOT fire seeks while finger is still dragging!
    expect(fakeAudio.seeks, isEmpty);

    await gesture.up();
    await tester.pump();

    // Exactly ONE clean seek fires upon release.
    expect(fakeAudio.seeks.length, 1);
    expect(fakeAudio.seeks.first.inSeconds, greaterThan(100));
  });

  test('NativeMediaBridge dispatches onOpenPlayer alongside onMediaAction and onExternalMedia', () async {
    final bridge = NativeMediaBridge();
    String? action;
    String? openKind;
    ExternalMediaPayload? external;

    bridge.setMediaActionHandler((a, _, _) => action = a);
    bridge.setExternalMediaHandler((p) => external = p);
    bridge.setOpenPlayerHandler((k) => openKind = k);

    const codec = StandardMethodCodec();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    await messenger.handlePlatformMessage(
      'org.vid4/native_media',
      codec.encodeMethodCall(const MethodCall('onOpenPlayer', {'kind': 'audio'})),
      (_) {},
    );
    await messenger.handlePlatformMessage(
      'org.vid4/native_media',
      codec.encodeMethodCall(const MethodCall('onMediaAction', {'action': 'next', 'mediaKind': 'audio'})),
      (_) {},
    );
    await messenger.handlePlatformMessage(
      'org.vid4/native_media',
      codec.encodeMethodCall(const MethodCall('onExternalMedia', {
        'uri': '/storage/Music/a.mp3',
        'mediaType': 'audio',
        'fileName': 'a.mp3',
        'title': 'a',
        'format': 'mp3',
      })),
      (_) {},
    );

    expect(openKind, 'audio');
    expect(action, 'next');
    expect(external?.fileName, 'a.mp3');
  });

  testWidgets('DynamicIslandSheet renders camera preview and Enable Overlay cleanly', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          home: Scaffold(body: DynamicIslandSheet()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Dynamic Island'), findsOneWidget);
    expect(find.text('Enable Overlay'), findsOneWidget);
    expect(find.text('Idle state tucks onto your camera'), findsOneWidget);
  });

  testWidgets('AudioPlayerScreen Favorite button updates heart icon live on tap', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.into(db.mediaFiles).insert(
          MediaFilesCompanion.insert(
            externalId: 'track_1',
            uri: '/storage/Music/song.mp3',
            mediaType: 'audio',
            fileName: 'song.mp3',
            title: 'Smooth Track',
            format: 'mp3',
            folderPath: '/storage/Music',
            folderName: 'Music',
            durationMs: const Value(200000),
            dateModifiedMs: Value(now),
            dateAddedMs: Value(now),
          ),
        );
    final fakeAudio = _FakeAudioNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          audioPlaybackProvider.overrideWith(() => fakeAudio),
        ],
        child: const MaterialApp(home: AudioPlayerScreen()),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.text('Added to Favorites'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(find.text('Removed from Favorites'), findsOneWidget);
  });
}
