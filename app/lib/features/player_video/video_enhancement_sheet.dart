import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/video_enhancement.dart';
import '../../state/app_providers.dart';
import '../../state/video_player_controller.dart';

/// Dedicated non-destructive video rendering & color-processing control panel.
class VideoEnhancementSheet extends ConsumerWidget {
  const VideoEnhancementSheet({super.key});

  Future<void> _update(WidgetRef ref, VideoEnhancementSettings next) async {
    await ref.read(videoEnhancementProvider.notifier).update(next);
    await ref.read(videoPlaybackProvider.notifier).applyEnhancement(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(videoEnhancementProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.paddingOf(context).bottom),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.auto_fix_high_rounded, color: AppTheme.electricVioletBright),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Video Enhancement',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => _update(ref, const VideoEnhancementSettings()),
                  child: const Text('Reset'),
                ),
              ],
            ),
            Text(
              'Real-time rendering pipeline filters only — original files are never modified.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),

            // Mode presets
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in VideoEnhancementMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: settings.mode == mode,
                    onSelected: (_) => _update(ref, VideoEnhancementSettings.preset(mode)),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            _slider(
              'Brightness',
              settings.brightness,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, brightness: v)),
            ),
            _slider(
              'Contrast',
              settings.contrast,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, contrast: v)),
            ),
            _slider(
              'Saturation',
              settings.saturation,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, saturation: v)),
            ),
            _slider(
              'Hue',
              settings.hue,
              -180.0,
              180.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, hue: v)),
              suffix: '°',
              isDegrees: true,
            ),
            _slider(
              'Gamma',
              settings.gamma,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, gamma: v)),
            ),
            _slider(
              'Sharpness',
              settings.sharpness,
              0.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, sharpness: v)),
            ),
            _slider(
              'Temperature',
              settings.temperature,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, temperature: v)),
            ),
            _slider(
              'Tint (Green ↔ Magenta)',
              settings.tint,
              -1.0,
              1.0,
              (v) => _update(ref, settings.copyWith(mode: VideoEnhancementMode.custom, tint: v)),
            ),
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('HDR Tone Mapping'),
              subtitle: const Text('Balanced brightness for HDR videos'),
              value: settings.hdrToneMapping,
              onChanged: (v) => _update(ref, settings.copyWith(hdrToneMapping: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hardware Decoding'),
              subtitle: const Text('Uses GPU when supported with automatic fallback'),
              value: settings.hardwareAcceleration,
              onChanged: (v) => _update(ref, settings.copyWith(hardwareAcceleration: v)),
            ),
          ],
        );
      },
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    String suffix = '%',
    bool isDegrees = false,
  }) {
    final display = isDegrees
        ? '${value.round()}$suffix'
        : '${(value * 100).round()}$suffix';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text(
                display,
                style: const TextStyle(fontSize: 12, color: AppTheme.electricVioletBright),
              ),
            ],
          ),
          Slider(value: value, min: min, max: max, onChanged: onChanged),
        ],
      ),
    );
  }
}
