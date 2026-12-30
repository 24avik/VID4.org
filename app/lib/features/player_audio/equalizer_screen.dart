import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/media_formats.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/audio_dsp_settings.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';

/// Beginner-first Sound screen:
/// 1. Single master toggle (`Sound Enhancement`) with live tone curve preview.
/// 2. 6 one-tap everyday profiles (`Balanced`, `Extra Bass`, `Clear Voice`,
///    `Music Plus`, `Cinema`, `Night Mode`) combining full DSP curves + safety limiter.
/// 3. Just 3 simple, effective sliders (`Bass`, `Clarity`, `Surround`).
/// 4. Speaker & Video Volume Boost up to 200% with automatic anti-clipping protection.
/// All technical controls (10/20-band EQ, preamp, balance, crossfade, output
/// toggles, custom presets) stay cleanly tucked inside a collapsed `Advanced Controls` section.
class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  static const _dspThrottle = Duration(milliseconds: 180);

  Timer? _dspDebounce;
  bool _dspPending = false;
  bool _showAdvanced = false;
  int? _draggingBand;
  double? _bassDraft;
  double? _clarityDraft;
  double? _boostDraft;

  @override
  void dispose() {
    _dspDebounce?.cancel();
    super.dispose();
  }

  Future<void> _pushDspToPlayers(AudioDspSettings next) async {
    await ref.read(audioPlaybackProvider.notifier).applyDspSettings(next);
    if (!mounted) return;
    await ref.read(videoPlaybackProvider.notifier).applyDspSettings(next);
  }

  Future<void> _apply(AudioDspSettings next) async {
    _dspDebounce?.cancel();
    _dspPending = false;
    _bassDraft = null;
    _clarityDraft = null;
    await ref.read(audioDspProvider.notifier).update(next);
    if (!mounted) return;
    await _pushDspToPlayers(next);
  }

  void _applyLive(AudioDspSettings next) {
    ref.read(audioDspProvider.notifier).updateLive(next);
    _scheduleDspPush();
  }

  void _scheduleDspPush() {
    _dspPending = true;
    _dspDebounce?.cancel();
    _dspDebounce = Timer(_dspThrottle, () {
      if (!mounted || !_dspPending) return;
      _dspPending = false;
      final cur = ref.read(audioDspProvider);
      _pushDspToPlayers(cur);
    });
  }

  Future<void> _commitLive() async {
    _dspDebounce?.cancel();
    _dspPending = false;
    if (mounted) {
      setState(() {
        _bassDraft = null;
        _clarityDraft = null;
      });
    }
    await ref.read(audioDspProvider.notifier).persist();
    if (!mounted) return;
    await _pushDspToPlayers(ref.read(audioDspProvider));
  }

  bool _isModified(AudioDspSettings dsp) {
    final anyBand = dsp.bands10.any((v) => v.abs() > 0.1) || dsp.bands20.any((v) => v.abs() > 0.1);
    return anyBand ||
        dsp.bassBoost > 0.02 ||
        dsp.virtualSurround > 0.02 ||
        dsp.preampDb.abs() > 0.05 ||
        dsp.stereoBalance.abs() > 0.02 ||
        dsp.loudnessNormalization ||
        (dsp.activePreset != 'Balanced' && dsp.activePreset != 'Flat');
  }

  Future<void> _resetToBalanced() async {
    HapticFeedback.selectionClick();
    final cur = ref.read(audioDspProvider);
    final next = cur.applyProfile(SoundProfile.builtIn.first);
    await _apply(next);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          persist: false,
          content: Text('Reset to Balanced sound'),
          duration: Duration(milliseconds: 1500),
        ),
      );
  }

  Future<void> _saveCustomPreset(AudioDspSettings dsp) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SavePresetDialog(),
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    final trimmed = name.trim();
    await ref.read(mediaRepositoryProvider).saveCustomEqPreset(trimmed, dsp.bands10);
    await _apply(dsp.copyWith(activePreset: trimmed));
    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('Saved preset "$trimmed"'),
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  IconData _profileIcon(String name) {
    return switch (name) {
      'Balanced' => Icons.tune_rounded,
      'Extra Bass' => Icons.speaker_rounded,
      'Clear Voice' => Icons.record_voice_over_rounded,
      'Music Plus' => Icons.music_note_rounded,
      'Cinema' => Icons.movie_outlined,
      'Night Mode' => Icons.nightlight_outlined,
      _ => Icons.graphic_eq_rounded,
    };
  }

  String _formatSigned(double v, {int decimals = 0}) {
    final rounded = double.parse(v.toStringAsFixed(decimals));
    if (rounded.abs() < 0.05) return decimals == 0 ? '0' : '0.0';
    final abs = decimals == 0 ? rounded.abs().round().toString() : rounded.abs().toStringAsFixed(decimals);
    return rounded > 0 ? '+$abs' : '−$abs';
  }

  String _formatCompactBandDb(double v) {
    if (v.abs() < 0.15) return '0';
    final isWhole = (v - v.roundToDouble()).abs() < 0.08;
    final txt = isWhole ? v.abs().round().toString() : v.abs().toStringAsFixed(1);
    return v > 0 ? '+$txt' : '−$txt';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dsp = ref.watch(audioDspProvider);
    final video = ref.watch(videoPlaybackProvider);
    final audio = ref.watch(audioPlaybackProvider);
    final isProcessing = dsp.enabled && !dsp.safeDirectAudio;
    final modified = _isModified(dsp);
    final bottomPad = 28 + MediaQuery.paddingOf(context).bottom;

    final activeTitle = video.hasMedia
        ? 'Video · ${video.current!.file.title}'
        : (audio.hasTrack ? 'Music · ${audio.current!.file.title}' : 'Applies to Music & Video');

    final boostPct = (_boostDraft ?? (video.hasMedia ? video.volume : audio.volume)).clamp(0.0, 200.0);
    final isBoosted = boostPct > 100.5;

    final effectiveActiveName =
        (dsp.activePreset == 'Flat' || dsp.activePreset == 'Balanced') ? 'Balanced' : dsp.activePreset;

    final statusSubtitle = isProcessing
        ? '${dsp.activePreset == 'Flat' ? 'Custom' : dsp.activePreset} · Safe anti-clipping ${dsp.limiterEnabled ? 'on' : 'off'}'
        : 'Original audio · pick a mode below to enhance';

    final bassVal = _bassDraft ?? dsp.simpleBassLevel;
    final clarityVal = _clarityDraft ?? dsp.simpleClarityLevel;
    final surroundVal = dsp.virtualSurround;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sound'),
        actions: [
          if (modified)
            TextButton(
              onPressed: _resetToBalanced,
              child: Text(
                'Reset',
                style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 6, 16, bottomPad),
        children: [
          // 1. Master toggle + live tone response preview
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isProcessing
                              ? AppTheme.accent
                              : cs.onSurfaceVariant.withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sound Enhancement',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              statusSubtitle,
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.25),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: isProcessing,
                        onChanged: (on) {
                          HapticFeedback.selectionClick();
                          final cur = ref.read(audioDspProvider);
                          if (on) {
                            final isFlat = !_isModified(cur);
                            final next = isFlat
                                ? cur.applyProfile(SoundProfile.builtIn[3]) // Music Plus
                                : cur.copyWith(enabled: true, safeDirectAudio: false, limiterEnabled: true);
                            _apply(next);
                          } else {
                            _apply(cur.copyWith(enabled: false));
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: CustomPaint(
                      painter: _EqCurvePainter(
                        bands: dsp.activeBands,
                        isActive: isProcessing,
                        isDark: isDark,
                        gridColor: cs.outline.withValues(alpha: isDark ? 0.55 : 0.85),
                        labelColor: cs.onSurfaceVariant.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        video.hasMedia
                            ? Icons.movie_outlined
                            : (audio.hasTrack ? Icons.music_note_rounded : Icons.speaker_outlined),
                        size: 13.5,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          activeTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. One-Tap Sound Modes (2-column grid built with Rows so text scale never overflows)
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 10),
            child: Text(
              'Choose a Sound Mode',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          for (var i = 0; i < SoundProfile.builtIn.length; i += 2) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ProfileTile(
                    icon: _profileIcon(SoundProfile.builtIn[i].name),
                    title: SoundProfile.builtIn[i].name,
                    subtitle: SoundProfile.builtIn[i].description,
                    selected: SoundProfile.builtIn[i].name == 'Balanced'
                        ? !isProcessing
                        : (effectiveActiveName == SoundProfile.builtIn[i].name && isProcessing),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _apply(ref.read(audioDspProvider).applyProfile(SoundProfile.builtIn[i]));
                    },
                  ),
                ),
                const SizedBox(width: 10),
                if (i + 1 < SoundProfile.builtIn.length)
                  Expanded(
                    child: _ProfileTile(
                      icon: _profileIcon(SoundProfile.builtIn[i + 1].name),
                      title: SoundProfile.builtIn[i + 1].name,
                      subtitle: SoundProfile.builtIn[i + 1].description,
                      selected: effectiveActiveName == SoundProfile.builtIn[i + 1].name && isProcessing,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _apply(ref.read(audioDspProvider).applyProfile(SoundProfile.builtIn[i + 1]));
                      },
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
            if (i + 2 < SoundProfile.builtIn.length) const SizedBox(height: 10),
          ],
          const SizedBox(height: 16),

          // 3. Only 3 effortless, effective sliders (Bass, Clarity, Surround)
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Quick Adjust',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        'Double-tap to reset',
                        style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StudioSliderRow(
                    label: 'Bass',
                    hint: 'Punch & warmth',
                    valueText: _formatSigned(bassVal),
                    value: bassVal,
                    min: -10,
                    max: 10,
                    defaultValue: 0,
                    bipolar: true,
                    active: isProcessing,
                    isDark: isDark,
                    onChanged: (v) {
                      final snapped = v.abs() < 0.45 ? 0.0 : v;
                      final cur = ref.read(audioDspProvider);
                      final stableClarity = _clarityDraft ?? cur.simpleClarityLevel;
                      setState(() {
                        _bassDraft = snapped;
                        _clarityDraft = stableClarity;
                      });
                      _applyLive(cur.withSimpleTone(bass: snapped, clarity: stableClarity));
                    },
                    onChangeEnd: _commitLive,
                    onReset: () => _apply(ref.read(audioDspProvider).withSimpleTone(bass: 0.0)),
                  ),
                  _StudioSliderRow(
                    label: 'Clarity',
                    hint: 'Voices & detail',
                    valueText: _formatSigned(clarityVal),
                    value: clarityVal,
                    min: -10,
                    max: 10,
                    defaultValue: 0,
                    bipolar: true,
                    active: isProcessing,
                    isDark: isDark,
                    onChanged: (v) {
                      final snapped = v.abs() < 0.45 ? 0.0 : v;
                      final cur = ref.read(audioDspProvider);
                      final stableBass = _bassDraft ?? cur.simpleBassLevel;
                      setState(() {
                        _clarityDraft = snapped;
                        _bassDraft = stableBass;
                      });
                      _applyLive(cur.withSimpleTone(bass: stableBass, clarity: snapped));
                    },
                    onChangeEnd: _commitLive,
                    onReset: () => _apply(ref.read(audioDspProvider).withSimpleTone(clarity: 0.0)),
                  ),
                  _StudioSliderRow(
                    label: 'Surround',
                    hint: 'Open, airy soundstage',
                    valueText: surroundVal < 0.02 ? 'Off' : '${(surroundVal * 100).round()}%',
                    value: surroundVal,
                    min: 0,
                    max: 1,
                    defaultValue: 0,
                    bipolar: false,
                    active: isProcessing,
                    isDark: isDark,
                    onChanged: (v) {
                      final snapped = v < 0.03 ? 0.0 : v;
                      final cur = ref.read(audioDspProvider);
                      _applyLive(cur.withSimpleTone(surround: snapped));
                    },
                    onChangeEnd: _commitLive,
                    onReset: () => _apply(ref.read(audioDspProvider).withSimpleTone(surround: 0.0)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Volume Boost (up to 200% for quiet videos & tracks)
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Volume Boost',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isBoosted
                                  ? 'Soft limiter protects speakers above 100%'
                                  : 'Amplify quiet videos & music up to 200%',
                              style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: isBoosted
                              ? AppTheme.accent.withValues(alpha: 0.16)
                              : cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${boostPct.round()}%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isBoosted ? AppTheme.accent : cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: isBoosted ? AppTheme.accent : cs.onSurface,
                      thumbColor: isBoosted ? AppTheme.accent : cs.onSurface,
                    ),
                    child: Slider(
                      value: boostPct,
                      min: 0,
                      max: 200,
                      divisions: 40,
                      onChanged: (v) {
                        setState(() => _boostDraft = v);
                      },
                      onChangeEnd: (v) {
                        setState(() => _boostDraft = null);
                        ref.read(videoPlaybackProvider.notifier).setVolume(v);
                        ref.read(audioPlaybackProvider.notifier).setVolume(v);
                      },
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final preset in [100, 125, 150, 175, 200])
                        ChoiceChip(
                          label: Text('$preset%'),
                          selected: (boostPct - preset).abs() < 3,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _boostDraft = null);
                            ref.read(videoPlaybackProvider.notifier).setVolume(preset.toDouble());
                            ref.read(audioPlaybackProvider.notifier).setVolume(preset.toDouble());
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Collapsible Advanced Controls (hidden by default for beginners)
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _showAdvanced = !_showAdvanced);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.equalizer_rounded,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Advanced Controls',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '10/20-band EQ, balance, crossfade & output',
                            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _showAdvanced ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_showAdvanced) ...[
            const SizedBox(height: 12),
            _buildAdvancedSection(context, dsp, isProcessing, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildAdvancedSection(
    BuildContext context,
    AudioDspSettings dsp,
    bool isProcessing,
    bool isDark,
  ) {
    final cs = Theme.of(context).colorScheme;
    final presetsAsync = ref.watch(eqPresetsProvider);
    final freqs = dsp.activeFrequencies;
    final bands = dsp.activeBands;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Saved custom presets (only shown if any exist) + Save button
        presetsAsync.when(
          data: (presets) {
            final custom = presets.where((p) => p.isCustom).toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _saveCustomPreset(dsp),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                    label: const Text('Save Custom'),
                  ),
                  for (final p in custom)
                    ChoiceChip(
                      label: Text(p.name),
                      selected: dsp.activePreset == p.name,
                      onSelected: (_) {
                        final next = dsp.applyPreset(p).copyWith(
                              enabled: true,
                              safeDirectAudio: false,
                              limiterEnabled: true,
                            );
                        _apply(next);
                      },
                    ),
                ],
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // Graphic EQ Rack
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _BandModeToggle(
                      use20Bands: dsp.use20Bands,
                      onChanged: (use20) {
                        HapticFeedback.selectionClick();
                        _apply(ref.read(audioDspProvider).copyWith(use20Bands: use20));
                      },
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Headroom', style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
                        Text(
                          '${_formatSigned(dsp.effectivePreampDb, decimals: 1)} dB',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: CustomPaint(
                    painter: _EqCurvePainter(
                      bands: bands,
                      isActive: isProcessing,
                      isDark: isDark,
                      gridColor: cs.outline.withValues(alpha: isDark ? 0.65 : 0.9),
                      labelColor: cs.onSurfaceVariant.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 168,
                  child: dsp.use20Bands
                      ? ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: freqs.length,
                          itemBuilder: (context, idx) {
                            final db = idx < bands.length ? bands[idx] : 0.0;
                            return SizedBox(
                              width: 38,
                              child: _BipolarBandFader(
                                freqLabel: MediaFormats.formatFreqLabel(freqs[idx]),
                                dbLabel: _formatCompactBandDb(db),
                                db: db,
                                isActive: isProcessing,
                                isDragging: _draggingBand == idx,
                                isDark: isDark,
                                onDragStart: () => setState(() => _draggingBand = idx),
                                onChanged: (val) => _onBandDrag(idx, val),
                                onDragEnd: () {
                                  setState(() => _draggingBand = null);
                                  _commitLive();
                                },
                                onDoubleTap: () => _resetSingleBand(idx),
                              ),
                            );
                          },
                        )
                      : Row(
                          children: [
                            for (var idx = 0; idx < freqs.length; idx++)
                              Expanded(
                                child: _BipolarBandFader(
                                  freqLabel: MediaFormats.formatFreqLabel(freqs[idx]),
                                  dbLabel: _formatCompactBandDb(idx < bands.length ? bands[idx] : 0.0),
                                  db: idx < bands.length ? bands[idx] : 0.0,
                                  isActive: isProcessing,
                                  isDragging: _draggingBand == idx,
                                  isDark: isDark,
                                  onDragStart: () => setState(() => _draggingBand = idx),
                                  onChanged: (val) => _onBandDrag(idx, val),
                                  onDragEnd: () {
                                    setState(() => _draggingBand = null);
                                    _commitLive();
                                  },
                                  onDoubleTap: () => _resetSingleBand(idx),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Technical sliders
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StudioSliderRow(
                  label: 'Preamp',
                  hint: 'Overall volume offset before EQ',
                  valueText: '${_formatSigned(dsp.preampDb, decimals: 1)} dB',
                  value: dsp.preampDb,
                  min: -12,
                  max: 12,
                  defaultValue: 0,
                  bipolar: true,
                  active: isProcessing,
                  isDark: isDark,
                  onChanged: (v) {
                    final snapped = v.abs() < 0.35 ? 0.0 : v;
                    final cur = ref.read(audioDspProvider);
                    _applyLive(cur.copyWith(enabled: true, safeDirectAudio: false, preampDb: snapped));
                  },
                  onChangeEnd: _commitLive,
                  onReset: () => _apply(ref.read(audioDspProvider).copyWith(preampDb: 0.0)),
                ),
                _StudioSliderRow(
                  label: 'Stereo Balance',
                  hint: 'Shift sound left or right',
                  valueText: dsp.stereoBalance.abs() < 0.03
                      ? 'Center'
                      : (dsp.stereoBalance < 0
                          ? 'L ${(dsp.stereoBalance.abs() * 100).round()}%'
                          : 'R ${(dsp.stereoBalance * 100).round()}%'),
                  value: dsp.stereoBalance,
                  min: -1,
                  max: 1,
                  defaultValue: 0,
                  bipolar: true,
                  active: isProcessing,
                  isDark: isDark,
                  onChanged: (v) {
                    final snapped = v.abs() < 0.03 ? 0.0 : v;
                    final cur = ref.read(audioDspProvider);
                    _applyLive(cur.copyWith(enabled: true, safeDirectAudio: false, stereoBalance: snapped));
                  },
                  onChangeEnd: _commitLive,
                  onReset: () => _apply(ref.read(audioDspProvider).copyWith(stereoBalance: 0.0)),
                ),
                _StudioSliderRow(
                  label: 'Crossfade',
                  hint: 'Blend between consecutive songs',
                  valueText: dsp.crossfadeSeconds < 0.05
                      ? 'Off'
                      : '${dsp.crossfadeSeconds.toStringAsFixed(1)}s',
                  value: dsp.crossfadeSeconds,
                  min: 0,
                  max: 12,
                  defaultValue: 0,
                  bipolar: false,
                  active: true,
                  isDark: isDark,
                  onChanged: (v) => _applyLive(ref.read(audioDspProvider).copyWith(crossfadeSeconds: v)),
                  onChangeEnd: _commitLive,
                  onReset: () => _apply(ref.read(audioDspProvider).copyWith(crossfadeSeconds: 0.0)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Output & Protection toggles
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Bypass Audio Effects'),
                subtitle: const Text('Play completely unprocessed audio when enabled'),
                value: dsp.safeDirectAudio,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  final cur = ref.read(audioDspProvider);
                  _apply(cur.copyWith(safeDirectAudio: v, enabled: v ? cur.enabled : true));
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Anti-Clipping Protection'),
                subtitle: const Text('Auto-headroom scaling prevents distorted peaks'),
                value: dsp.limiterEnabled,
                onChanged: (v) => _apply(ref.read(audioDspProvider).copyWith(limiterEnabled: v)),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Loudness Normalization'),
                subtitle: const Text('Levels multichannel & ReplayGain-tagged tracks'),
                value: dsp.loudnessNormalization,
                onChanged: (v) => _apply(ref.read(audioDspProvider).copyWith(loudnessNormalization: v)),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('ReplayGain'),
                subtitle: const Text('Uses embedded track gain tags'),
                value: dsp.replayGain,
                onChanged: (v) => _apply(ref.read(audioDspProvider).copyWith(replayGain: v)),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Gapless Playback'),
                subtitle: const Text('No silence between album tracks'),
                value: dsp.gaplessPlayback,
                onChanged: (v) => _apply(ref.read(audioDspProvider).copyWith(gaplessPlayback: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _onBandDrag(int idx, double rawDb) {
    final snapped = rawDb.abs() < 0.35 ? 0.0 : rawDb;
    ref.read(audioDspProvider.notifier).setBandLive(idx, snapped);
    _scheduleDspPush();
  }

  Future<void> _resetSingleBand(int idx) async {
    HapticFeedback.selectionClick();
    ref.read(audioDspProvider.notifier).setBandLive(idx, 0.0);
    await _commitLive();
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bg = selected
        ? AppTheme.accent.withValues(alpha: isDark ? 0.14 : 0.08)
        : cs.surface;
    final borderColor = selected
        ? AppTheme.accent
        : cs.outline.withValues(alpha: isDark ? 0.75 : 1.0);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: selected ? 1.4 : 1.0),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? AppTheme.accent : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? (isDark ? Colors.white : AppTheme.accent) : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BandModeToggle extends StatelessWidget {
  const _BandModeToggle({required this.use20Bands, required this.onChanged});

  final bool use20Bands;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withValues(alpha: 0.7), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option(context, '10-Band', !use20Bands, () => onChanged(false)),
          _option(context, '20-Band', use20Bands, () => onChanged(true)),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, String text, bool active, VoidCallback onTap) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? Colors.white : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _EqCurvePainter extends CustomPainter {
  _EqCurvePainter({
    required this.bands,
    required this.isActive,
    required this.isDark,
    required this.gridColor,
    required this.labelColor,
  });

  final List<double> bands;
  final bool isActive;
  final bool isDark;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const leftGutter = 24.0;
    const vPad = 6.0;
    final chartW = math.max(1.0, size.width - leftGutter);
    final chartH = math.max(1.0, size.height - vPad * 2);
    final zeroY = vPad + chartH / 2;

    final linePaint = Paint()
      ..color = gridColor.withValues(alpha: isDark ? 0.35 : 0.45)
      ..strokeWidth = 0.7;
    final zeroPaint = Paint()
      ..color = gridColor.withValues(alpha: isDark ? 0.85 : 0.95)
      ..strokeWidth = 1.0;

    for (final entry in [(vPad, '+12'), (zeroY, '0'), (vPad + chartH, '−12')]) {
      final y = entry.$1;
      canvas.drawLine(Offset(leftGutter, y), Offset(size.width, y), y == zeroY ? zeroPaint : linePaint);

      final tp = TextPainter(
        text: TextSpan(
          text: entry.$2,
          style: TextStyle(
            fontSize: 8.5,
            color: labelColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    if (bands.isEmpty) return;

    final pts = <Offset>[];
    final count = bands.length;
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? leftGutter + chartW / 2 : leftGutter + (i / (count - 1)) * chartW;
      final norm = (bands[i].clamp(-12.0, 12.0)) / 12.0;
      final y = zeroY - norm * (chartH / 2);
      pts.add(Offset(x, y));
    }

    final strokePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      strokePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(strokePath)
      ..lineTo(pts.last.dx, zeroY)
      ..lineTo(pts.first.dx, zeroY)
      ..close();

    final curveColor = isActive ? AppTheme.accent : labelColor.withValues(alpha: 0.55);
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          curveColor.withValues(alpha: isActive ? 0.16 : 0.06),
          curveColor.withValues(alpha: 0.02),
          curveColor.withValues(alpha: isActive ? 0.16 : 0.06),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(leftGutter, vPad, chartW, chartH));
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(
      strokePath,
      Paint()
        ..color = curveColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 2.0 : 1.5
        ..strokeCap = StrokeCap.round,
    );

    if (count <= 10) {
      final dotPaint = Paint()..color = curveColor;
      for (final p in pts) {
        canvas.drawCircle(p, isActive ? 2.4 : 1.8, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EqCurvePainter old) {
    if (old.isActive != isActive || old.isDark != isDark || old.gridColor != gridColor) {
      return true;
    }
    if (old.bands.length != bands.length) return true;
    for (var i = 0; i < bands.length; i++) {
      if ((old.bands[i] - bands[i]).abs() > 0.01) return true;
    }
    return false;
  }
}

class _BipolarBandFader extends StatelessWidget {
  const _BipolarBandFader({
    required this.freqLabel,
    required this.dbLabel,
    required this.db,
    required this.isActive,
    required this.isDragging,
    required this.isDark,
    required this.onDragStart,
    required this.onChanged,
    required this.onDragEnd,
    required this.onDoubleTap,
  });

  final String freqLabel;
  final String dbLabel;
  final double db;
  final bool isActive;
  final bool isDragging;
  final bool isDark;
  final VoidCallback onDragStart;
  final ValueChanged<double> onChanged;
  final VoidCallback onDragEnd;
  final VoidCallback onDoubleTap;

  double _dbFromDy(double dy, double height) {
    const pad = 10.0;
    final usable = math.max(1.0, height - pad * 2);
    final norm = ((dy - pad) / usable).clamp(0.0, 1.0);
    return (1.0 - norm * 2.0) * 12.0;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final nonZero = db.abs() >= 0.15;

    return Semantics(
      label: '$freqLabel hertz band',
      value: '${db.toStringAsFixed(1)} dB',
      child: Column(
        children: [
          SizedBox(
            height: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                dbLabel,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isDragging || nonZero ? FontWeight.w600 : FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: !isActive
                      ? cs.onSurfaceVariant.withValues(alpha: 0.55)
                      : (isDragging || nonZero ? AppTheme.accent : cs.onSurfaceVariant),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onDoubleTap: onDoubleTap,
                  onVerticalDragStart: (d) {
                    HapticFeedback.selectionClick();
                    onDragStart();
                    onChanged(_dbFromDy(d.localPosition.dy, h));
                  },
                  onVerticalDragUpdate: (d) => onChanged(_dbFromDy(d.localPosition.dy, h)),
                  onVerticalDragEnd: (_) => onDragEnd(),
                  onVerticalDragCancel: onDragEnd,
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, h),
                    painter: _BipolarVerticalTrackPainter(
                      valueNorm: (db.clamp(-12.0, 12.0)) / 12.0,
                      isActive: isActive,
                      isDragging: isDragging,
                      isDark: isDark,
                      inactiveTrack: isDark ? const Color(0xFF27272E) : const Color(0xFFDCDCE2),
                      zeroTickColor: cs.onSurfaceVariant.withValues(alpha: 0.45),
                      thumbNeutralFill: isDark ? const Color(0xFFE4E4E7) : cs.surface,
                      thumbNeutralBorder: isDark ? const Color(0xFF52525B) : const Color(0xFFA1A1AA),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 15,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                freqLabel,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isDragging ? FontWeight.w700 : FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isDragging ? cs.onSurface : cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BipolarVerticalTrackPainter extends CustomPainter {
  _BipolarVerticalTrackPainter({
    required this.valueNorm,
    required this.isActive,
    required this.isDragging,
    required this.isDark,
    required this.inactiveTrack,
    required this.zeroTickColor,
    required this.thumbNeutralFill,
    required this.thumbNeutralBorder,
  });

  final double valueNorm;
  final bool isActive;
  final bool isDragging;
  final bool isDark;
  final Color inactiveTrack;
  final Color zeroTickColor;
  final Color thumbNeutralFill;
  final Color thumbNeutralBorder;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final cx = size.width / 2;
    final top = pad;
    final bottom = size.height - pad;
    final centerY = (top + bottom) / 2;
    final halfH = (bottom - top) / 2;

    canvas.drawLine(
      Offset(cx, top),
      Offset(cx, bottom),
      Paint()
        ..color = inactiveTrack
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      Offset(cx - 6, centerY),
      Offset(cx + 6, centerY),
      Paint()
        ..color = zeroTickColor
        ..strokeWidth = 1.0,
    );

    final thumbY = centerY - valueNorm.clamp(-1.0, 1.0) * halfH;
    final hasValue = (thumbY - centerY).abs() > 1.5;
    if (hasValue) {
      canvas.drawLine(
        Offset(cx, centerY),
        Offset(cx, thumbY),
        Paint()
          ..color = isActive ? AppTheme.accent : zeroTickColor
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }

    if (isDragging) {
      canvas.drawCircle(
        Offset(cx, thumbY),
        12,
        Paint()..color = AppTheme.accent.withValues(alpha: 0.16),
      );
    }

    final r = isDragging ? 6.5 : 5.2;
    final showAccentThumb = isActive && (hasValue || isDragging);
    canvas.drawCircle(
      Offset(cx, thumbY),
      r,
      Paint()
        ..color = isDark
            ? (showAccentThumb ? Colors.white : thumbNeutralFill)
            : (showAccentThumb ? AppTheme.accent : thumbNeutralFill),
    );
    canvas.drawCircle(
      Offset(cx, thumbY),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = showAccentThumb ? 1.8 : 1.2
        ..color = showAccentThumb ? AppTheme.accent : thumbNeutralBorder,
    );
  }

  @override
  bool shouldRepaint(covariant _BipolarVerticalTrackPainter old) {
    return (old.valueNorm - valueNorm).abs() > 0.002 ||
        old.isActive != isActive ||
        old.isDragging != isDragging ||
        old.isDark != isDark;
  }
}

class _StudioSliderRow extends StatefulWidget {
  const _StudioSliderRow({
    required this.label,
    required this.hint,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.defaultValue,
    required this.bipolar,
    required this.active,
    required this.isDark,
    required this.onChanged,
    required this.onChangeEnd,
    required this.onReset,
  });

  final String label;
  final String hint;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final double defaultValue;
  final bool bipolar;
  final bool active;
  final bool isDark;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;
  final VoidCallback onReset;

  @override
  State<_StudioSliderRow> createState() => _StudioSliderRowState();
}

class _StudioSliderRowState extends State<_StudioSliderRow> {
  bool _dragging = false;

  double _valFromDx(double dx, double width) {
    const pad = 8.0;
    final usable = math.max(1.0, width - pad * 2);
    final t = ((dx - pad) / usable).clamp(0.0, 1.0);
    return widget.min + t * (widget.max - widget.min);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isNonDefault = (widget.value - widget.defaultValue).abs() > (widget.max - widget.min) * 0.02;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      widget.hint,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.valueText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: widget.active && (isNonDefault || _dragging)
                      ? AppTheme.accent
                      : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final norm = ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);
                final zeroNorm = widget.bipolar
                    ? ((widget.defaultValue - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0)
                    : 0.0;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onDoubleTap: () {
                    HapticFeedback.selectionClick();
                    widget.onReset();
                  },
                  onHorizontalDragStart: (d) {
                    setState(() => _dragging = true);
                    widget.onChanged(_valFromDx(d.localPosition.dx, w));
                  },
                  onHorizontalDragUpdate: (d) => widget.onChanged(_valFromDx(d.localPosition.dx, w)),
                  onHorizontalDragEnd: (_) {
                    setState(() => _dragging = false);
                    widget.onChangeEnd();
                  },
                  onHorizontalDragCancel: () {
                    setState(() => _dragging = false);
                    widget.onChangeEnd();
                  },
                  onTapUp: (d) {
                    widget.onChanged(_valFromDx(d.localPosition.dx, w));
                    widget.onChangeEnd();
                  },
                  child: CustomPaint(
                    size: Size(w, 30),
                    painter: _HorizontalStudioTrackPainter(
                      valueNorm: norm,
                      originNorm: zeroNorm,
                      bipolar: widget.bipolar,
                      isActive: widget.active,
                      isDragging: _dragging,
                      isDark: widget.isDark,
                      inactiveTrack: widget.isDark ? const Color(0xFF27272E) : const Color(0xFFDCDCE2),
                      tickColor: cs.onSurfaceVariant.withValues(alpha: 0.45),
                      thumbNeutralFill: widget.isDark ? const Color(0xFFE4E4E7) : cs.surface,
                      thumbNeutralBorder: widget.isDark ? const Color(0xFF52525B) : const Color(0xFFA1A1AA),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalStudioTrackPainter extends CustomPainter {
  _HorizontalStudioTrackPainter({
    required this.valueNorm,
    required this.originNorm,
    required this.bipolar,
    required this.isActive,
    required this.isDragging,
    required this.isDark,
    required this.inactiveTrack,
    required this.tickColor,
    required this.thumbNeutralFill,
    required this.thumbNeutralBorder,
  });

  final double valueNorm;
  final double originNorm;
  final bool bipolar;
  final bool isActive;
  final bool isDragging;
  final bool isDark;
  final Color inactiveTrack;
  final Color tickColor;
  final Color thumbNeutralFill;
  final Color thumbNeutralBorder;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final cy = size.height / 2;
    final startX = pad;
    final endX = size.width - pad;
    final usable = endX - startX;
    final originX = startX + originNorm * usable;
    final thumbX = startX + valueNorm * usable;

    canvas.drawLine(
      Offset(startX, cy),
      Offset(endX, cy),
      Paint()
        ..color = inactiveTrack
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    if (bipolar) {
      canvas.drawLine(
        Offset(originX, cy - 5),
        Offset(originX, cy + 5),
        Paint()
          ..color = tickColor
          ..strokeWidth = 1.0,
      );
    }

    final hasFill = (thumbX - originX).abs() > 1.5;
    if (hasFill) {
      canvas.drawLine(
        Offset(originX, cy),
        Offset(thumbX, cy),
        Paint()
          ..color = isActive ? AppTheme.accent : tickColor
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round,
      );
    }

    if (isDragging) {
      canvas.drawCircle(
        Offset(thumbX, cy),
        13,
        Paint()..color = AppTheme.accent.withValues(alpha: 0.16),
      );
    }

    final r = isDragging ? 7.5 : 6.2;
    final showAccent = isActive && (hasFill || isDragging);
    canvas.drawCircle(
      Offset(thumbX, cy),
      r,
      Paint()
        ..color = isDark
            ? (showAccent ? Colors.white : thumbNeutralFill)
            : (showAccent ? AppTheme.accent : thumbNeutralFill),
    );
    canvas.drawCircle(
      Offset(thumbX, cy),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = showAccent ? 1.8 : 1.2
        ..color = showAccent ? AppTheme.accent : thumbNeutralBorder,
    );
  }

  @override
  bool shouldRepaint(covariant _HorizontalStudioTrackPainter old) {
    return (old.valueNorm - valueNorm).abs() > 0.002 ||
        old.originNorm != originNorm ||
        old.isActive != isActive ||
        old.isDragging != isDragging ||
        old.isDark != isDark;
  }
}

class _SavePresetDialog extends StatefulWidget {
  const _SavePresetDialog();

  @override
  State<_SavePresetDialog> createState() => _SavePresetDialogState();
}

class _SavePresetDialogState extends State<_SavePresetDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Custom Preset'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLength: 28,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Preset name',
          hintText: 'e.g. Late Night, Headphones',
        ),
        onSubmitted: (val) => Navigator.pop(context, val),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ctrl.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
