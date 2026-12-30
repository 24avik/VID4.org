import 'dart:convert';
import 'dart:math' as math;
import '../../core/constants/media_formats.dart';

class EqPreset {
  const EqPreset({
    required this.name,
    required this.bands10,
    this.isCustom = false,
  });

  final String name;
  final List<double> bands10; // dB values in -12 .. +12
  final bool isCustom;

  static const List<EqPreset> builtIn = [
    EqPreset(name: 'Flat', bands10: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
    EqPreset(name: 'Bass Boost', bands10: [6, 5, 3.5, 1.5, 0, 0, 0, 0, 0, 0]),
    EqPreset(name: 'Deep Bass', bands10: [8, 7, 5, 2, -0.5, -0.5, 0.5, 1.5, 1.5, 1]),
    EqPreset(name: 'Vocal', bands10: [-2, -1.5, 0, 2, 4.5, 4.5, 3, 1, -0.5, -1]),
    EqPreset(name: 'Classical', bands10: [3.5, 3, 2, 1.5, -1, -1, 0, 2, 3, 3.5]),
    EqPreset(name: 'Rock', bands10: [4.5, 3.5, 2, -1, -2, 0.5, 2.5, 4, 4.5, 4]),
    EqPreset(name: 'Jazz', bands10: [3.5, 2.5, 1.5, 2, -1.5, -1.5, 0, 1.5, 2.5, 3]),
    EqPreset(name: 'Electronic', bands10: [5.5, 4.5, 2, -0.5, -1.5, 1, 2.5, 4, 4.5, 3.5]),
    EqPreset(name: 'Acoustic', bands10: [3, 2.5, 1, 1, 2, 1.5, 2, 3, 2.5, 1.5]),
  ];

  /// Interpolates 10-band gains smoothly into 20-band gains.
  static List<double> interpolate10To20(List<double> b10) {
    final safe = List<double>.generate(10, (i) => i < b10.length ? b10[i] : 0.0);
    return List<double>.generate(20, (i) {
      final pos = i * (9 / 19);
      final lo = pos.floor();
      final hi = math.min(lo + 1, 9);
      final frac = pos - lo;
      return safe[lo] * (1 - frac) + safe[hi] * frac;
    });
  }
}

/// Beginner-friendly one-tap sound profile combining EQ curve, bass punch,
/// soundstage width, loudness leveling, and automatic anti-clipping protection.
class SoundProfile {
  const SoundProfile({
    required this.name,
    required this.description,
    required this.bands10,
    this.bassBoost = 0.0,
    this.virtualSurround = 0.0,
    this.loudnessNormalization = false,
    this.limiterEnabled = true,
  });

  final String name;
  final String description;
  final List<double> bands10;
  final double bassBoost;
  final double virtualSurround;
  final bool loudnessNormalization;
  final bool limiterEnabled;

  static const List<SoundProfile> builtIn = [
    SoundProfile(
      name: 'Balanced',
      description: 'Original sound',
      bands10: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      bassBoost: 0.0,
      virtualSurround: 0.0,
      loudnessNormalization: false,
      limiterEnabled: false,
    ),
    SoundProfile(
      name: 'Extra Bass',
      description: 'Deep punchy beat',
      bands10: [5.5, 5.0, 3.5, 1.5, 0.0, 0.0, 0.5, 1.0, 1.0, 0.5],
      bassBoost: 0.45,
      virtualSurround: 0.12,
      loudnessNormalization: false,
      limiterEnabled: true,
    ),
    SoundProfile(
      name: 'Clear Voice',
      description: 'Crisp dialogue',
      bands10: [-2.0, -1.5, 0.0, 1.5, 3.5, 4.5, 3.5, 2.0, 0.5, 0.0],
      bassBoost: 0.0,
      virtualSurround: 0.0,
      loudnessNormalization: true,
      limiterEnabled: true,
    ),
    SoundProfile(
      name: 'Music Plus',
      description: 'Rich & lively',
      bands10: [4.0, 3.5, 1.5, 0.0, -0.5, 0.5, 2.0, 3.5, 4.0, 3.0],
      bassBoost: 0.25,
      virtualSurround: 0.30,
      loudnessNormalization: false,
      limiterEnabled: true,
    ),
    SoundProfile(
      name: 'Cinema',
      description: 'Wide movie audio',
      bands10: [4.0, 3.0, 1.5, 0.5, 1.5, 2.5, 2.5, 2.0, 2.0, 1.5],
      bassBoost: 0.30,
      virtualSurround: 0.45,
      loudnessNormalization: true,
      limiterEnabled: true,
    ),
    SoundProfile(
      name: 'Night Mode',
      description: 'Even, gentle volume',
      bands10: [1.5, 1.0, 0.5, 0.5, 1.5, 2.0, 1.0, 0.0, -1.0, -1.5],
      bassBoost: 0.0,
      virtualSurround: 0.0,
      loudnessNormalization: true,
      limiterEnabled: true,
    ),
  ];

  /// Computes a musically smooth 10-band curve from two simple controls:
  /// [bass] (-10..+10) and [clarity] (-10..+10).
  static List<double> simpleToneBands({
    required double bass,
    required double clarity,
  }) {
    final b = bass.clamp(-10.0, 10.0) / 10.0; // -1 .. +1
    final c = clarity.clamp(-10.0, 10.0) / 10.0; // -1 .. +1
    // Musical shelving/bell weights per band: [31, 62, 125, 250, 500, 1k, 2k, 4k, 8k, 16k]
    const bassWeights = [7.0, 6.5, 4.8, 2.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
    const clarityWeights = [0.0, 0.0, 0.0, 0.0, 1.0, 3.0, 4.8, 5.5, 4.2, 2.5];
    return List<double>.generate(
      10,
      (i) => (b * bassWeights[i] + c * clarityWeights[i]).clamp(-12.0, 12.0),
    );
  }
}

/// Complete audio DSP configuration with built-in anti-clipping headroom calculation.
class AudioDspSettings {
  const AudioDspSettings({
    this.enabled = true,
    this.use20Bands = false,
    this.activePreset = 'Balanced',
    this.bands10 = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.bands20 = const [
      0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
      0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    ],
    this.preampDb = 0.0, // -12 .. +12 dB
    this.bassBoost = 0.0, // 0 .. 1.0
    this.virtualSurround = 0.0, // 0 .. 1.0
    this.stereoBalance = 0.0, // -1.0 (left) .. 1.0 (right)
    this.replayGain = false,
    this.loudnessNormalization = false,
    this.limiterEnabled = true,
    this.safeDirectAudio = false,
    this.crossfadeSeconds = 0.0, // 0 .. 12s
    this.gaplessPlayback = true,
  });

  final bool enabled;
  final bool use20Bands;
  final String activePreset;
  final List<double> bands10;
  final List<double> bands20;
  final double preampDb;
  final double bassBoost;
  final double virtualSurround;
  final double stereoBalance;
  final bool replayGain;
  final bool loudnessNormalization;
  final bool limiterEnabled;
  final bool safeDirectAudio;
  final double crossfadeSeconds;
  final bool gaplessPlayback;

  List<double> get activeBands => use20Bands ? bands20 : bands10;
  List<int> get activeFrequencies =>
      use20Bands ? MediaFormats.eq20BandFrequencies : MediaFormats.eq10BandFrequencies;

  /// Simplified Bass knob (-10 .. +10) derived from low EQ bands.
  double get simpleBassLevel {
    if (bands10.length < 3) return (bassBoost * 10.0).clamp(-10.0, 10.0);
    final bandAvg = bands10[0] * 0.4 + bands10[1] * 0.4 + bands10[2] * 0.2;
    return (bandAvg / 0.636).clamp(-10.0, 10.0);
  }

  /// Simplified Clarity knob (-10 .. +10) derived from presence/treble EQ bands.
  double get simpleClarityLevel {
    if (bands10.length < 9) return 0.0;
    final avg = bands10[5] * 0.2 + bands10[6] * 0.3 + bands10[7] * 0.3 + bands10[8] * 0.2;
    return (avg / 0.453).clamp(-10.0, 10.0);
  }

  bool get hasActiveFilters {
    if (!enabled || safeDirectAudio) return false;
    final hasBand = activeBands.any((g) => g.abs() >= 0.2);
    return hasBand ||
        preampDb.abs() > 0.05 ||
        bassBoost > 0.05 ||
        virtualSurround > 0.05 ||
        stereoBalance.abs() > 0.02 ||
        loudnessNormalization ||
        replayGain;
  }

  /// Effective preamp gain after automatic anti-clipping headroom protection.
  /// Applied natively via libmpv `volume` so preamp and peak protection work on
  /// every device without relying on stripped lavfi `volume` or `alimiter` filters.
  double get effectivePreampDb {
    final maxBandBoost = activeBands.fold<double>(0.0, (m, v) => v > m ? v : m);
    final bassExtra = bassBoost * 3.0;
    final surroundExtra = virtualSurround * 1.4;
    if (!limiterEnabled && maxBandBoost <= 0.1 && bassBoost <= 0.05 && virtualSurround <= 0.05) {
      return preampDb.clamp(-12.0, 12.0);
    }
    final peakRisk = math.max(maxBandBoost, math.max(bassExtra * 1.4, surroundExtra));
    final factor = limiterEnabled ? 0.45 : 0.60;
    final headroomCompensation = peakRisk > 0 ? -(peakRisk * factor) : 0.0;
    return (preampDb + headroomCompensation).clamp(-12.0, 6.0);
  }

  /// Converts [userVolume0to200] plus DSP preamp/headroom protection into the
  /// actual native libmpv `volume` setting (0..200), keeping slider UI untouched.
  double effectivePlaybackVolume(double userVolume0to200) {
    final base = userVolume0to200.clamp(0.0, 200.0);
    if (!enabled || safeDirectAudio) return base;
    final gainDb = effectivePreampDb;
    if (gainDb.abs() < 0.05) return base;
    final linear = math.pow(10.0, gainDb / 20.0).toDouble();
    final scaled = base * linear;
    // Softly prevent extreme clipping when >100% volume boost is stacked with heavy EQ boosts.
    final ceiling = (limiterEnabled && base > 100.5) ? 185.0 : 200.0;
    return scaled.clamp(0.0, ceiling);
  }

  /// Generates a universal libmpv `af` chain using ONLY `equalizer` biquad nodes.
  ///
  /// The prebuilt `media_kit_libs_android_video` libmpv binaries are compiled with
  /// `--disable-filters --enable-filter=overlay --enable-filter=equalizer`, so
  /// emitting `volume`, `bass`, `extrastereo`, `dynaudnorm`, `alimiter`, or `pan`
  /// inside `lavfi=[...]` fails on every Android device. Restricting the graph to
  /// Nyquist-safe `equalizer` filters guarantees consistent DSP across all devices
  /// (arm64-v8a, armeabi-v7a, API 24–36, mono voice notes, stereo music, 5.1 video).
  String toMpvAudioFilterChain({
    bool forceIgnoreSafeMode = false,
    bool forceLimiter = false, // kept for signature compatibility; handled natively via volume headroom
    int? sampleRateHz,
    int? channelCount,
    bool minimalFallback = false,
  }) {
    final useDsp = enabled && (!safeDirectAudio || forceIgnoreSafeMode);
    if (!useDsp) return '';

    final safeSr = (sampleRateHz != null && sampleRateHz > 0) ? sampleRateHz : 48000;
    final maxFreq = safeSr * 0.45;
    final filters = <String>[];

    void addEq(int freq, double q, double gainDb, {String? channel}) {
      if (freq <= 0 || freq >= maxFreq) return;
      final g = gainDb.clamp(-18.0, 12.0);
      if (g.abs() < 0.2) return;
      final chPart = channel != null ? ':c=$channel' : '';
      filters.add(
        'equalizer=f=$freq:t=q:w=${q.toStringAsFixed(2)}:g=${g.toStringAsFixed(1)}$chPart',
      );
    }

    if (minimalFallback) {
      // Compact 5-band core fallback for unusual ROMs or very tight audio buffers.
      const coreFreqs = [60, 230, 910, 3600, 14000];
      final b = bands10;
      double avg(int i0, int i1) {
        final v0 = i0 < b.length ? b[i0] : 0.0;
        final v1 = i1 < b.length ? b[i1] : 0.0;
        return (v0 + v1) * 0.5;
      }
      final coreGains = [
        avg(0, 1) + bassBoost * 4.5,
        avg(2, 3) + bassBoost * 2.0 - virtualSurround * 1.0,
        avg(4, 5),
        avg(6, 7) + virtualSurround * 2.0,
        avg(8, 9) + virtualSurround * 2.5,
      ];
      for (var i = 0; i < coreFreqs.length; i++) {
        addEq(coreFreqs[i], 1.0, coreGains[i]);
      }
    } else {
      final freqs = activeFrequencies;
      final gains = activeBands;
      final qWidth = use20Bands ? 1.8 : 1.1;
      for (var i = 0; i < freqs.length && i < gains.length; i++) {
        addEq(freqs[i], qWidth, gains[i].clamp(-12.0, 12.0));
      }

      if (bassBoost > 0.05) {
        // Wide-Q low-end biquad boost synthesized purely with `equalizer`.
        addEq(55, 0.70, (bassBoost * 6.5).clamp(0.0, 6.5));
        addEq(110, 0.80, (bassBoost * 4.5).clamp(0.0, 4.5));
      }

      if (virtualSurround > 0.05) {
        // Psychoacoustic open-stage voicing (cuts boxy low-mids, lifts presence & air).
        addEq(280, 1.20, -(virtualSurround * 2.2));
        addEq(3500, 1.00, virtualSurround * 2.6);
        addEq(10000, 0.90, virtualSurround * 3.8);
      }

      // Channel-scoped broadband attenuation shifts stereo image left/right on >=2ch tracks.
      final isStereoOrMore = channelCount == null || channelCount >= 2;
      if (isStereoOrMore && stereoBalance.abs() > 0.02) {
        final attDb = -(stereoBalance.abs() * 18.0).clamp(0.0, 18.0);
        final targetCh = stereoBalance > 0 ? 'FL' : 'FR';
        addEq(700, 0.20, attDb, channel: targetCh);
      }
    }

    if (filters.isEmpty) return '';
    return 'lavfi=[${filters.join(',')}]';
  }

  /// Applies a beginner-friendly one-tap [SoundProfile] cleanly.
  AudioDspSettings applyProfile(SoundProfile profile) {
    final isBalanced = profile.name == 'Balanced';
    return copyWith(
      enabled: !isBalanced,
      safeDirectAudio: false,
      activePreset: profile.name,
      bands10: List<double>.from(profile.bands10),
      bands20: EqPreset.interpolate10To20(profile.bands10),
      bassBoost: profile.bassBoost,
      virtualSurround: profile.virtualSurround,
      loudnessNormalization: profile.loudnessNormalization,
      limiterEnabled: profile.limiterEnabled,
      preampDb: 0.0,
      stereoBalance: 0.0,
    );
  }

  /// Updates sound using the 3 simple controls (Bass, Clarity, Surround).
  AudioDspSettings withSimpleTone({
    double? bass,
    double? clarity,
    double? surround,
  }) {
    final nextBass = (bass ?? simpleBassLevel).clamp(-10.0, 10.0);
    final nextClarity = (clarity ?? simpleClarityLevel).clamp(-10.0, 10.0);
    final nextSurround = (surround ?? virtualSurround).clamp(0.0, 1.0);
    final bands = SoundProfile.simpleToneBands(bass: nextBass, clarity: nextClarity);
    final extraBassPunch = nextBass > 0 ? ((nextBass / 10.0) * 0.45).clamp(0.0, 0.45) : 0.0;
    final allFlat = nextBass.abs() < 0.15 && nextClarity.abs() < 0.15 && nextSurround < 0.02;
    return copyWith(
      enabled: !allFlat,
      safeDirectAudio: false,
      activePreset: allFlat ? 'Balanced' : 'Custom',
      bands10: bands,
      bands20: EqPreset.interpolate10To20(bands),
      bassBoost: extraBassPunch,
      virtualSurround: nextSurround,
      limiterEnabled: !allFlat,
      preampDb: 0.0,
    );
  }

  AudioDspSettings applyPreset(EqPreset preset) {
    return copyWith(
      activePreset: preset.name,
      bands10: List<double>.from(preset.bands10),
      bands20: EqPreset.interpolate10To20(preset.bands10),
    );
  }

  AudioDspSettings copyWith({
    bool? enabled,
    bool? use20Bands,
    String? activePreset,
    List<double>? bands10,
    List<double>? bands20,
    double? preampDb,
    double? bassBoost,
    double? virtualSurround,
    double? stereoBalance,
    bool? replayGain,
    bool? loudnessNormalization,
    bool? limiterEnabled,
    bool? safeDirectAudio,
    double? crossfadeSeconds,
    bool? gaplessPlayback,
  }) {
    return AudioDspSettings(
      enabled: enabled ?? this.enabled,
      use20Bands: use20Bands ?? this.use20Bands,
      activePreset: activePreset ?? this.activePreset,
      bands10: bands10 ?? this.bands10,
      bands20: bands20 ?? this.bands20,
      preampDb: (preampDb ?? this.preampDb).clamp(-12.0, 12.0),
      bassBoost: (bassBoost ?? this.bassBoost).clamp(0.0, 1.0),
      virtualSurround: (virtualSurround ?? this.virtualSurround).clamp(0.0, 1.0),
      stereoBalance: (stereoBalance ?? this.stereoBalance).clamp(-1.0, 1.0),
      replayGain: replayGain ?? this.replayGain,
      loudnessNormalization: loudnessNormalization ?? this.loudnessNormalization,
      limiterEnabled: limiterEnabled ?? this.limiterEnabled,
      safeDirectAudio: safeDirectAudio ?? this.safeDirectAudio,
      crossfadeSeconds: (crossfadeSeconds ?? this.crossfadeSeconds).clamp(0.0, 12.0),
      gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'use20Bands': use20Bands,
        'activePreset': activePreset,
        'bands10': bands10,
        'bands20': bands20,
        'preampDb': preampDb,
        'bassBoost': bassBoost,
        'virtualSurround': virtualSurround,
        'stereoBalance': stereoBalance,
        'replayGain': replayGain,
        'loudnessNormalization': loudnessNormalization,
        'limiterEnabled': limiterEnabled,
        'safeDirectAudio': safeDirectAudio,
        'crossfadeSeconds': crossfadeSeconds,
        'gaplessPlayback': gaplessPlayback,
      };

  factory AudioDspSettings.fromJson(Map<String, dynamic> json) {
    final raw10 = (json['bands10'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        List<double>.filled(10, 0.0);
    final raw20 = (json['bands20'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        EqPreset.interpolate10To20(raw10);
    return AudioDspSettings(
      enabled: json['enabled'] as bool? ?? true,
      use20Bands: json['use20Bands'] as bool? ?? false,
      activePreset: json['activePreset'] as String? ?? 'Balanced',
      bands10: raw10.length == 10 ? raw10 : List<double>.filled(10, 0.0),
      bands20: raw20.length == 20 ? raw20 : EqPreset.interpolate10To20(raw10),
      preampDb: (json['preampDb'] as num?)?.toDouble() ?? 0.0,
      bassBoost: (json['bassBoost'] as num?)?.toDouble() ?? 0.0,
      virtualSurround: (json['virtualSurround'] as num?)?.toDouble() ?? 0.0,
      stereoBalance: (json['stereoBalance'] as num?)?.toDouble() ?? 0.0,
      replayGain: json['replayGain'] as bool? ?? false,
      loudnessNormalization: json['loudnessNormalization'] as bool? ?? false,
      limiterEnabled: json['limiterEnabled'] as bool? ?? true,
      safeDirectAudio: json['safeDirectAudio'] as bool? ?? false,
      crossfadeSeconds: (json['crossfadeSeconds'] as num?)?.toDouble() ?? 0.0,
      gaplessPlayback: json['gaplessPlayback'] as bool? ?? true,
    );
  }

  String encode() => jsonEncode(toJson());
}

/// Simple synchronized LRC lyrics line model & parser.
class LyricLine {
  const LyricLine({required this.timestamp, required this.text});
  final Duration timestamp;
  final String text;

  static List<LyricLine> parseLrc(String raw) {
    final regex = RegExp(r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\](.*)');
    final out = <LyricLine>[];
    for (final line in raw.split('\n')) {
      final m = regex.firstMatch(line.trim());
      if (m == null) continue;
      final min = int.parse(m.group(1)!);
      final sec = int.parse(m.group(2)!);
      final fracStr = m.group(3) ?? '0';
      final ms = int.parse(fracStr.padRight(3, '0').substring(0, 3));
      final text = (m.group(4) ?? '').trim();
      if (text.isNotEmpty) {
        out.add(LyricLine(
          timestamp: Duration(minutes: min, seconds: sec, milliseconds: ms),
          text: text,
        ));
      }
    }
    out.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return out;
  }
}
