import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vid4_player/app.dart';
import 'package:vid4_player/data/database/app_database.dart';
import 'package:vid4_player/state/app_providers.dart';

void main() {
  testWidgets('Switching AMOLED -> Dark -> Light -> AMOLED never crashes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MediaFlowApp(initialLocation: '/settings'),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Dark
    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Tap Light
    await tester.tap(find.text('Light'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Tap AMOLED
    await tester.tap(find.text('AMOLED'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Toggle Grid View & Quality Badges
    await tester.tap(find.text('Grid View by Default'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show Quality Badges'));
    await tester.pumpAndSettle();
  });
}
