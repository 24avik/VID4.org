import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/features/home/home_screen.dart';
import 'package:vid4_player/state/app_providers.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('Empty Home renders one calm onboarding state without stacked permission boxes',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pumpAndSettle();

    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Allow & Scan'), findsOneWidget);
    expect(find.text('Pick Folder'), findsOneWidget);
    expect(find.text('Media permission needed'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Populated Home renders hero Continue Watching, Videos, Music, and Playlists cleanly on 320x568',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = MediaRepository(db);
    final now = DateTime.now().millisecondsSinceEpoch;
    await repo.upsertScannedItems([
      NativeScanItem(
        externalId: 'vid_h1',
        uri: '/storage/Movies/sample1.mp4',
        mediaType: 'video',
        fileName: 'sample1.mp4',
        title: 'Ocean Documentary',
        format: 'mp4',
        mimeType: 'video/mp4',
        folderPath: '/storage/Movies',
        folderName: 'Movies',
        fileSize: 52428800,
        durationMs: 600000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
      NativeScanItem(
        externalId: 'aud_h1',
        uri: '/storage/Music/song1.mp3',
        mediaType: 'audio',
        fileName: 'song1.mp3',
        title: 'Evening Echoes',
        format: 'mp3',
        mimeType: 'audio/mpeg',
        folderPath: '/storage/Music',
        folderName: 'Music',
        fileSize: 4096000,
        durationMs: 210000,
        width: 0,
        height: 0,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
    ]);
    final videos = await repo.getMedia(mediaType: 'video');
    await repo.savePlaybackProgress(
      mediaId: videos.first.file.id,
      positionMs: 120000,
      durationMs: 600000,
      recordHistory: true,
    );
    final pl = await repo.createPlaylist('Weekend Watch');
    await repo.addItemsToPlaylist(pl.id, [videos.first.file.id]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();

    expect(find.text('Continue Watching'), findsOneWidget);
    expect(find.text('Recent Videos'), findsOneWidget);
    expect(find.text('Ocean Documentary'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Recent Music'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Recent Music'), findsOneWidget);
    expect(find.text('Evening Echoes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Weekend Watch'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Your Playlists'), findsOneWidget);
    expect(find.text('Weekend Watch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
