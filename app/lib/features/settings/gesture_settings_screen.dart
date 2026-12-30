import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/gesture_settings.dart';
import '../../state/app_providers.dart';

class GestureSettingsScreen extends ConsumerWidget {
  const GestureSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gestureSettingsProvider);
    Future<void> save(GestureSettings next) => ref.read(gestureSettingsProvider.notifier).update(next);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gesture Controls'),
        actions: [
          TextButton(
            onPressed: () => save(const GestureSettings()),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.paddingOf(context).bottom),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Gesture Sensitivity', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '${(g.sensitivity * 100).round()}%',
                        style: const TextStyle(color: AppTheme.electricVioletBright, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Slider(
                    value: g.sensitivity,
                    min: 0.4,
                    max: 2.0,
                    divisions: 16,
                    onChanged: (v) => save(g.copyWith(sensitivity: v)),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Double-Tap Seek Step', style: TextStyle(fontWeight: FontWeight.w600)),
                      DropdownButton<int>(
                        value: g.seekStepSeconds,
                        items: const [
                          DropdownMenuItem(value: 5, child: Text('5s')),
                          DropdownMenuItem(value: 10, child: Text('10s')),
                          DropdownMenuItem(value: 15, child: Text('15s')),
                          DropdownMenuItem(value: 30, child: Text('30s')),
                        ],
                        onChanged: (v) {
                          if (v != null) save(g.copyWith(seekStepSeconds: v));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Single tap'),
                  subtitle: const Text('Show / hide player controls'),
                  value: g.singleTapToggleControls,
                  onChanged: (v) => save(g.copyWith(singleTapToggleControls: v)),
                ),
                SwitchListTile(
                  title: const Text('Double tap left'),
                  subtitle: Text('Rewind ${g.seekStepSeconds} seconds'),
                  value: g.doubleTapSeekLeft,
                  onChanged: (v) => save(g.copyWith(doubleTapSeekLeft: v)),
                ),
                SwitchListTile(
                  title: const Text('Double tap right'),
                  subtitle: Text('Forward ${g.seekStepSeconds} seconds'),
                  value: g.doubleTapSeekRight,
                  onChanged: (v) => save(g.copyWith(doubleTapSeekRight: v)),
                ),
                SwitchListTile(
                  title: const Text('Swipe vertically left'),
                  subtitle: const Text('Adjust screen brightness'),
                  value: g.verticalSwipeBrightness,
                  onChanged: (v) => save(g.copyWith(verticalSwipeBrightness: v)),
                ),
                SwitchListTile(
                  title: const Text('Swipe vertically right'),
                  subtitle: const Text('Adjust volume'),
                  value: g.verticalSwipeVolume,
                  onChanged: (v) => save(g.copyWith(verticalSwipeVolume: v)),
                ),
                SwitchListTile(
                  title: const Text('Swipe horizontally'),
                  subtitle: const Text('Scrub / seek video timeline'),
                  value: g.horizontalSwipeSeek,
                  onChanged: (v) => save(g.copyWith(horizontalSwipeSeek: v)),
                ),
                SwitchListTile(
                  title: const Text('Pinch outward'),
                  subtitle: const Text('Zoom into video'),
                  value: g.pinchZoom,
                  onChanged: (v) => save(g.copyWith(pinchZoom: v)),
                ),
                SwitchListTile(
                  title: const Text('Pinch inward'),
                  subtitle: const Text('Fit video to screen'),
                  value: g.pinchFit,
                  onChanged: (v) => save(g.copyWith(pinchFit: v)),
                ),
                SwitchListTile(
                  title: const Text('Long press'),
                  subtitle: const Text('Temporarily play at 2x speed'),
                  value: g.longPressDoubleSpeed,
                  onChanged: (v) => save(g.copyWith(longPressDoubleSpeed: v)),
                ),
                SwitchListTile(
                  title: const Text('Two-finger tap'),
                  subtitle: const Text('Toggle accidental-touch screen lock'),
                  value: g.twoFingerTapLock,
                  onChanged: (v) => save(g.copyWith(twoFingerTapLock: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
