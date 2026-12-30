import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vid4_player/app.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/data/repositories/media_repository.dart';
import 'package:vid4_player/state/app_providers.dart';

void main() {
  testWidgets('Zero bottom overflows on compact 320x568 & 1.35x text scale across tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = MediaRepository(db);
    await repo.seedDemoShowcaseIfRequested();

    Future<void> pumpTicks([int count = 6]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    final errors = <String>[];
    void record(String screen) {
      final ex = tester.takeException();
      if (ex != null) errors.add('[$screen] $ex');
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/home'),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await pumpTicks();
    record('Home');

    for (final tab in ['Videos', 'Music', 'Library', 'Settings']) {
      await tester.tap(find.text(tab).last);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await pumpTicks();
      record(tab);
    }

    // Check Private Folder PIN screen with keyboard inset
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(() => tester.view.resetViewInsets());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/private'),
      ),
    );
    await pumpTicks();
    record('PrivateFolder');

    // Check Equalizer screen
    tester.view.resetViewInsets();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/equalizer'),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await pumpTicks();
    record('Equalizer');

    // Check Storage Cleanup screen (scanning + completed summary)
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/cleanup'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    record('CleanupScanning');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 200));
    record('CleanupDone');

    // Check Splash screen
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/splash'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    record('Splash');
    await tester.pump(const Duration(milliseconds: 1400));

    expect(errors, isEmpty, reason: errors.join('\n'));
  });
}
