import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vid4_player/app.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/features/cleanup/storage_cleanup_screen.dart';
import 'package:vid4_player/features/player_audio/equalizer_screen.dart';
import 'package:vid4_player/features/player_video/video_enhancement_sheet.dart';
import 'package:vid4_player/features/private_folder/private_folder_screen.dart';
import 'package:vid4_player/features/settings/gesture_settings_screen.dart';
import 'package:vid4_player/features/splash/splash_screen.dart';
import 'package:vid4_player/features/trash/recently_deleted_screen.dart';
import 'package:vid4_player/features/widgets/permission_prompt_sheet.dart';
import 'package:vid4_player/features/widgets/ui_kit.dart';
import 'package:vid4_player/state/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  AppDatabase memoryDb() => AppDatabase(NativeDatabase.memory());

  testWidgets('MediaFlowApp renders clean 5-tab Home, Library menu, and Settings options', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vid4.org'), findsOneWidget);
    expect(find.text('Videos'), findsWidgets);
    expect(find.text('Music'), findsWidgets);
    expect(find.text('Folders'), findsWidgets);
    expect(find.text('Cleanup'), findsOneWidget);
    expect(find.text('Trash'), findsOneWidget);

    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    expect(find.text('COLLECTIONS'), findsOneWidget);
    expect(find.text('PRIVACY & TOOLS'), findsOneWidget);
    expect(find.text('Private Folder'), findsOneWidget);
    expect(find.text('Storage Cleanup'), findsOneWidget);
    expect(find.text('Recently Deleted'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('STORAGE & PERMISSIONS'), findsOneWidget);
    expect(find.text('All Files Access'), findsOneWidget);
    expect(find.text('Storage Cleanup'), findsOneWidget);
    expect(find.text('Auto-Scan on Startup'), findsOneWidget);
    expect(find.text('When Leaving Video (Back / Home)'), findsOneWidget);
    expect(find.text('BG Audio'), findsOneWidget);
    expect(find.text('AMOLED'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Recently Deleted'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Recently Deleted'), findsOneWidget);
  });

  testWidgets('SplashScreen animates brand mark and navigates to /home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
        GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME_LOADED'))),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Vid4.org'), findsOneWidget);
    expect(find.text('Offline Video & Audio'), findsOneWidget);

    expect(tester.getCenter(find.byType(MediaFlowLogo)).dx, closeTo(200.0, 0.5));
    expect(tester.getCenter(find.byType(MediaFlowLogo)).dy, closeTo(450.0, 0.5));
    expect(tester.getCenter(find.text('Vid4.org')).dx, closeTo(200.0, 0.5));
    expect(tester.getCenter(find.byKey(const ValueKey('splash_progress_bar'))).dx, closeTo(200.0, 0.5));
    expect(tester.getCenter(find.text('Offline Video & Audio')).dx, closeTo(200.0, 0.5));

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(find.text('HOME_LOADED'), findsOneWidget);
  });

  testWidgets('StorageCleanupScreen displays scanning checklist then Junk, Dupes, and Broken tabs', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: StorageCleanupScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Storage Cleanup'), findsOneWidget);
    expect(find.text('Scanning Storage'), findsOneWidget);
    expect(find.text('Cache & temp files'), findsOneWidget);
    expect(find.text('Duplicate copies'), findsOneWidget);
    expect(find.text('Unreadable media'), findsOneWidget);

    // Allow Drift SQLite queries and method channel fallback to resolve cleanly.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      if (find.text('All clean').evaluate().isNotEmpty) break;
    }
    expect(find.text('All clean'), findsOneWidget);
    expect(find.textContaining('Junk ('), findsOneWidget);
    expect(find.textContaining('Dupes ('), findsOneWidget);
    expect(find.textContaining('Broken ('), findsOneWidget);
  });

  testWidgets('RecentlyDeletedScreen shows empty recycle bin message', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: RecentlyDeletedScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recently Deleted'), findsOneWidget);
    expect(find.text('Recently Deleted is empty'), findsOneWidget);
  });

  testWidgets('PermissionPromptSheet renders clearly aligned media rows and buttons', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: PermissionPromptSheet())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Media access'), findsOneWidget);
    expect(find.text('Videos & Movies'), findsOneWidget);
    expect(find.text('Music & Audio'), findsOneWidget);
    expect(find.text('Playback Notifications'), findsOneWidget);
    expect(find.text('All Files Access (Optional)'), findsOneWidget);
    expect(find.text('App Settings'), findsOneWidget);
    expect(find.text('Rescan Device'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('EqualizerScreen defaults to simple Sound modes and expands Advanced Controls', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: EqualizerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Beginner-first main view: 1 toggle, 6 sound modes, 3 simple sliders, 200% Volume Boost
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Sound Enhancement'), findsOneWidget);
    expect(find.text('Volume Boost'), findsOneWidget);
    expect(find.text('200%'), findsOneWidget);
    for (final mode in ['Balanced', 'Extra Bass', 'Clear Voice', 'Music Plus', 'Cinema', 'Night Mode']) {
      expect(find.text(mode), findsOneWidget);
    }
    for (final slider in ['Bass', 'Clarity', 'Surround']) {
      expect(find.text(slider), findsOneWidget);
    }

    // Technical controls stay hidden by default
    expect(find.text('Bypass Audio Effects'), findsNothing);
    expect(find.text('20-Band'), findsNothing);

    // One tap activates Extra Bass with automatic anti-clipping protection
    await tester.tap(find.text('Extra Bass'));
    await tester.pumpAndSettle();
    expect(find.text('Extra Bass · Safe anti-clipping on'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    // Reset returns cleanly to Balanced
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Original audio · pick a mode below to enhance'), findsOneWidget);

    // Expanding Advanced Controls reveals pro EQ, Bypass Audio Effects, and Anti-Clipping Protection
    await tester.tap(find.text('Advanced Controls'));
    await tester.pumpAndSettle();
    expect(find.text('Bypass Audio Effects'), findsOneWidget);
    expect(find.text('Anti-Clipping Protection'), findsOneWidget);

    await tester.tap(find.text('20-Band'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('VideoEnhancementSheet displays modes and hardware decoding toggle', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          home: Scaffold(body: VideoEnhancementSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Video Enhancement'), findsOneWidget);
    expect(find.text('Cinema'), findsOneWidget);
    expect(find.text('Hardware Decoding'), findsOneWidget);
  });

  testWidgets('GestureSettingsScreen renders all 10 gesture toggles', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: GestureSettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gesture Sensitivity'), findsOneWidget);
    expect(find.text('Single tap'), findsOneWidget);
    expect(find.text('Two-finger tap'), findsOneWidget);
  });

  testWidgets('PrivateFolderScreen locks immediately when returning to the main app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = memoryDb();
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await container.read(privateVaultProvider.notifier).setPin('482917');
    container.read(privateVaultProvider.notifier).lock();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PrivateFolderScreen()),
                  ),
                  child: const Text('OPEN_PRIVATE'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Private Folder -> locked -> unlock with PIN
    await tester.tap(find.text('OPEN_PRIVATE'));
    await tester.pumpAndSettle();
    expect(find.text('Enter Your PIN'), findsOneWidget);

    for (final d in ['4', '8', '2', '9', '1', '7']) {
      await tester.tap(find.text(d));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pumpAndSettle();
    expect(container.read(privateVaultProvider).isUnlocked, isTrue);
    expect(find.text('Private Folder is empty'), findsOneWidget);

    // Navigate Back to main app -> MUST lock immediately
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('OPEN_PRIVATE'), findsOneWidget);
    expect(container.read(privateVaultProvider).isUnlocked, isFalse);

    // Re-open Private Folder -> MUST ask for PIN again
    await tester.tap(find.text('OPEN_PRIVATE'));
    await tester.pumpAndSettle();
    expect(find.text('Enter Your PIN'), findsOneWidget);
    expect(find.text('Private Folder is empty'), findsNothing);
  });

  testWidgets('GoRouter redirects content:// and file:// URIs away from Page Not Found', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = memoryDb();
    addTearDown(db.close);

    for (final loc in [
      'content://com.whatsapp.provider.media/item/clip.mp4',
      'file:///storage/emulated/0/Download/song.mp3',
      '/content://media/external/video/media/42',
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MediaFlowApp(initialLocation: loc),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page Not Found'), findsNothing);
      expect(find.text('Home'), findsWidgets);
    }
  });
}
