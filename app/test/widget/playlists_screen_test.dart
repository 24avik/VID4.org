import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/platform/native_media_bridge.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/features/playlists/playlists_screen.dart';
import 'package:vid4_player/state/app_providers.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<MediaRepository> seedSampleMedia(AppDatabase db) async {
    final repo = MediaRepository(db);
    final now = DateTime.now().millisecondsSinceEpoch;
    await repo.upsertScannedItems([
      NativeScanItem(
        externalId: 'vid_p1',
        uri: '/storage/Movies/intro.mp4',
        mediaType: 'video',
        fileName: 'intro.mp4',
        title: 'Intro Clip',
        format: 'mp4',
        mimeType: 'video/mp4',
        folderPath: '/storage/Movies',
        folderName: 'Movies',
        fileSize: 1024000,
        durationMs: 65000,
        width: 1920,
        height: 1080,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
      NativeScanItem(
        externalId: 'aud_p1',
        uri: '/storage/Music/track.mp3',
        mediaType: 'audio',
        fileName: 'track.mp3',
        title: 'Night Drive',
        format: 'mp3',
        mimeType: 'audio/mpeg',
        folderPath: '/storage/Music',
        folderName: 'Music',
        fileSize: 512000,
        durationMs: 185000,
        width: 0,
        height: 0,
        dateModifiedMs: now,
        dateAddedMs: now,
      ),
    ]);
    return repo;
  }

  testWidgets('Empty state, quick-start creation, Add Media picker, and Undo remove work cleanly',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await seedSampleMedia(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PlaylistsScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pumpAndSettle();

    // Rich empty state without stale cloud sync text
    expect(find.text('No playlists yet'), findsOneWidget);
    expect(find.text('Create Playlist'), findsOneWidget);
    expect(find.text('Watch Later'), findsOneWidget);
    expect(find.textContaining('Go + MySQL'), findsNothing);

    // Quick-start creates playlist and navigates to detail view showing empty-playlist state
    await tester.tap(find.text('Watch Later'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();

    expect(find.text('This playlist is empty'), findsOneWidget);
    expect(find.text('Add Media'), findsOneWidget);
    expect(find.text('Pick Videos'), findsOneWidget);
    expect(find.text('Pick Music'), findsOneWidget);

    // Add media via picker modal
    await tester.tap(find.text('Add Media'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Intro Clip'));
    await tester.pump();
    await tester.tap(find.text('Add 1 item'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();

    expect(find.text('Intro Clip'), findsOneWidget);
    expect(find.text('Play All'), findsOneWidget);

    // Remove item and undo restores it
    await tester.tap(find.byTooltip('Remove from playlist'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pumpAndSettle();
    expect(find.text('This playlist is empty'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();
    expect(find.text('Intro Clip'), findsOneWidget);
  });

  testWidgets('Private items are excluded from public playlists', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = await seedSampleMedia(db);
    final videos = await repo.getMedia(mediaType: 'video');
    final pl = await repo.createPlaylist('Mixed');
    await repo.addItemsToPlaylist(pl.id, [videos.first.file.id]);
    await repo.setMediaPrivate([videos.first.file.id], true);

    final playlists = await repo.getPlaylists();
    expect(playlists.first.itemCount, 0);
  });

  testWidgets('PlaylistsScreen has zero overflow on compact 320x568 at 1.35x text scale',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await seedSampleMedia(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PlaylistsScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
