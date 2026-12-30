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
    this.limiterEnabled = false,
    this.safeDirectAudio = true,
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
        limiterEnabled;
  }

  /// Effective preamp gain after automatic anti-clipping headroom protection.
  /// When the soft limiter is active we preserve more perceived loudness while
  /// preventing distortion on heavy bass or vocal boosts.
  double get effectivePreampDb {
    final maxBandBoost = activeBands.fold<double>(0.0, (m, v) => v > m ? v : m);
    final bassExtra = bassBoost * 3.0;
    if (!limiterEnabled && maxBandBoost <= 0.1 && bassBoost <= 0.05) {
      return preampDb.clamp(-12.0, 12.0);
    }
    final peakRisk = math.max(maxBandBoost, bassExtra * 1.4);
    final factor = limiterEnabled ? 0.40 : 0.60;
    final headroomCompensation = peakRisk > 0 ? -(peakRisk * factor) : 0.0;
    return (preampDb + headroomCompensation).clamp(-12.0, 6.0);
  }

  /// Generates a libmpv `af` lavfi filter chain for cross-platform Android & iOS DSP.
  /// Returns empty string on flat/default/safe mode so native playback never fails silently.
  /// When [forceLimiter] is true (e.g. volume boost above 100%), a gentle soft limiter is
  /// engaged even if DSP presets are off to protect speakers from clipping.
  String toMpvAudioFilterChain({bool forceIgnoreSafeMode = false, bool forceLimiter = false}) {
    final useDsp = enabled && (!safeDirectAudio || forceIgnoreSafeMode);
    if (!useDsp && !forceLimiter) return '';
    final filters = <String>[];

    if (useDsp) {
      final gain = effectivePreampDb;
      if (gain.abs() > 0.05 && (activeBands.any((g) => g.abs() >= 0.2) || bassBoost > 0.05 || preampDb.abs() > 0.05)) {
        filters.add('volume=${gain.toStringAsFixed(1)}dB');
      }

      final freqs = activeFrequencies;
      final gains = activeBands;
      final qWidth = use20Bands ? '1.8' : '1.1';
      for (var i = 0; i < freqs.length && i < gains.length; i++) {
        final g = gains[i].clamp(-12.0, 12.0);
        if (g.abs() >= 0.2) {
          filters.add('equalizer=f=${freqs[i]}:t=q:w=$qWidth:g=${g.toStringAsFixed(1)}');
        }
      }

      if (bassBoost > 0.05) {
        final bassDb = (bassBoost * 7.5).clamp(0.0, 7.5);
        filters.add('bass=g=${bassDb.toStringAsFixed(1)}:f=100:w=0.8');
      }

      if (virtualSurround > 0.05) {
        final width = (1.0 + virtualSurround * 0.85).clamp(1.0, 1.85);
        filters.add('extrastereo=m=${width.toStringAsFixed(2)}');
      }

      if (loudnessNormalization) {
        filters.add('dynaudnorm=f=150:g=15:m=4');
      }
    }

    if ((useDsp && limiterEnabled) || forceLimiter) {
      // Soft brickwall limiter at -0.5 dBFS prevents clipping/distortion.
      filters.add('alimiter=limit=0.94:attack=5:release=50');
    }

    if (useDsp && stereoBalance.abs() > 0.02) {
      final left = stereoBalance > 0 ? (1.0 - stereoBalance).clamp(0.0, 1.0) : 1.0;
      final right = stereoBalance < 0 ? (1.0 + stereoBalance).clamp(0.0, 1.0) : 1.0;
      filters.add('pan=stereo|c0=${left.toStringAsFixed(2)}*c0|c1=${right.toStringAsFixed(2)}*c1');
    }

    if (filters.isEmpty) return '';
    return 'lavfi=[${filters.join(',')}]';
  }

  /// Applies a beginner-friendly one-tap [SoundProfile] cleanly.
  AudioDspSettings applyProfile(SoundProfile profile) {
    final isBalanced = profile.name == 'Balanced';
    return copyWith(
      enabled: !isBalanced,
      safeDirectAudio: isBalanced,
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
      safeDirectAudio: allFlat,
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
      activePreset: json['activePreset'] as String? ?? 'Flat',
      bands10: raw10.length == 10 ? raw10 : List<double>.filled(10, 0.0),
      bands20: raw20.length == 20 ? raw20 : EqPreset.interpolate10To20(raw10),
      preampDb: (json['preampDb'] as num?)?.toDouble() ?? 0.0,
      bassBoost: (json['bassBoost'] as num?)?.toDouble() ?? 0.0,
      virtualSurround: (json['virtualSurround'] as num?)?.toDouble() ?? 0.0,
      stereoBalance: (json['stereoBalance'] as num?)?.toDouble() ?? 0.0,
      replayGain: json['replayGain'] as bool? ?? false,
      loudnessNormalization: json['loudnessNormalization'] as bool? ?? false,
      limiterEnabled: json['limiterEnabled'] as bool? ?? false,
      safeDirectAudio: json['safeDirectAudio'] as bool? ?? true,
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
