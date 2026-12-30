import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import 'ui_kit.dart';

/// Hassle-free, minimal bottom sheet to enable, configure, and preview the
/// camera-aligned Android Dynamic Island overlay in one place.
class DynamicIslandSheet extends ConsumerStatefulWidget {
  const DynamicIslandSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const DynamicIslandSheet(),
    );
  }

  @override
  ConsumerState<DynamicIslandSheet> createState() => _DynamicIslandSheetState();
}

class _DynamicIslandSheetState extends ConsumerState<DynamicIslandSheet> with WidgetsBindingObserver {
  bool _hasPermission = false;
  bool _waitingForSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission(fromSettingsReturn: _waitingForSettings);
    }
  }

  Future<void> _checkPermission({bool fromSettingsReturn = false}) async {
    if (!Platform.isAndroid) return;
    final granted = await ref.read(nativeMediaBridgeProvider).hasOverlayPermission();
    if (!mounted) return;
    setState(() {
      _hasPermission = granted;
      _waitingForSettings = false;
    });
    if (fromSettingsReturn && granted) {
      final prefs = ref.read(appPreferencesProvider);
      await ref.read(appPreferencesProvider.notifier).update(
            prefs.copyWith(dynamicIslandEnabled: true),
          );
      final bridge = ref.read(nativeMediaBridgeProvider);
      await bridge.setDynamicIslandEnabled(true);
      await bridge.setDynamicIslandDockEnabled(prefs.dynamicIslandDockOnCamera);
      await _triggerPreview();
    }
  }

  Future<void> _triggerPreview() async {
    final audio = ref.read(audioPlaybackProvider);
    final track = audio.current;
    final isPriv = track?.file.isPrivate ?? false;
    await ref.read(nativeMediaBridgeProvider).previewDynamicIsland(
          title: isPriv ? 'Private Audio' : (track?.file.title ?? 'Vid4.org'),
          subtitle: isPriv
              ? 'Vid4.org Vault'
              : (track?.metadata?.artist ?? 'Docked on your camera'),
        );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appPreferencesProvider);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Dynamic Island',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 4),
            Text(
              'Music controls aligned with your front camera when you leave Vid4.org.',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant, height: 1.35),
            ),
            const SizedBox(height: 16),

            // Minimal camera-dock visual preview
            Container(
              height: 76,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF101014) : const Color(0xFFECECF1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outline.withValues(alpha: 0.55)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Docked pure-black capsule wrapping camera hole
                  Container(
                    width: 118,
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.accent.withValues(alpha: 0.24),
                          ),
                          child: const Center(
                            child: CircleAvatar(radius: 3.2, backgroundColor: AppTheme.accent),
                          ),
                        ),
                        // Simulated camera punch-hole
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1C1C22),
                            border: Border.all(color: const Color(0xFF32323D), width: 0.8),
                          ),
                        ),
                        const MiniEqIndicator(isPlaying: true, size: 12),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      prefs.dynamicIslandDockOnCamera
                          ? 'Idle state tucks onto your camera'
                          : 'Stays as a compact pill at top',
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (!_hasPermission) ...[
              Text(
                '1. Tap Enable below\n2. Switch on "Display over other apps" — it turns on automatically when you return.',
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    setState(() => _waitingForSettings = true);
                    await ref.read(nativeMediaBridgeProvider).requestOverlayPermission();
                  },
                  child: const Text(
                    'Enable Overlay',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Not now', style: TextStyle(color: cs.onSurfaceVariant)),
              ),
            ] else ...[
              Divider(height: 1, color: cs.outline.withValues(alpha: 0.45)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show outside Vid4.org', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                subtitle: Text(
                  'Appears when music plays in background',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                value: prefs.dynamicIslandEnabled,
                onChanged: (v) async {
                  await ref.read(appPreferencesProvider.notifier).update(
                        prefs.copyWith(dynamicIslandEnabled: v),
                      );
                  await ref.read(nativeMediaBridgeProvider).setDynamicIslandEnabled(v);
                },
              ),
              Divider(height: 1, color: cs.outline.withValues(alpha: 0.45)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dock on camera when idle', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                subtitle: Text(
                  'Shrinks onto camera hole after 3 seconds',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                value: prefs.dynamicIslandDockOnCamera,
                onChanged: (v) async {
                  await ref.read(appPreferencesProvider.notifier).update(
                        prefs.copyWith(dynamicIslandDockOnCamera: v),
                      );
                  await ref.read(nativeMediaBridgeProvider).setDynamicIslandDockEnabled(v);
                },
              ),
              Divider(height: 1, color: cs.outline.withValues(alpha: 0.45)),
              const SizedBox(height: 16),
              SizedBox(
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _triggerPreview,
                  child: const Text(
                    'Preview on Screen',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Done', style: TextStyle(color: cs.onSurfaceVariant)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
