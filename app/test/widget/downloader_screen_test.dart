import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vid4_player/core/theme/app_theme.dart';
import 'package:vid4_player/domain/models/app_models.dart';
import 'package:vid4_player/features/downloader/downloader_screen.dart';

void main() {
  testWidgets('DownloaderScreen detects links, blocks invalid/social URLs, and fits 320x568', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.build(AppThemeMode.amoledViolet),
          home: const DownloaderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Downloader'), findsOneWidget);
    expect(find.text('Direct media link'), findsOneWidget);
    expect(find.text('Your downloads will appear here'), findsOneWidget);

    // Direct media file detection
    await tester.enterText(find.byType(TextField), 'https://example.com/clip.mp4');
    await tester.pumpAndSettle();
    expect(find.text('Detected: Direct media file'), findsOneWidget);

    // Social platform link shows honest explanation instead of bypassing restrictions
    await tester.enterText(find.byType(TextField), 'https://youtu.be/abc123');
    await tester.pumpAndSettle();
    expect(find.text('Detected: YouTube'), findsOneWidget);
    await tester.tap(find.text('Download media'));
    await tester.pumpAndSettle();
    expect(find.textContaining('official permitted integration'), findsOneWidget);

    // Invalid loopback URL is blocked
    await tester.enterText(find.byType(TextField), 'http://127.0.0.1/test.mp4');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download media'));
    await tester.pumpAndSettle();
    expect(find.textContaining('loopback'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
