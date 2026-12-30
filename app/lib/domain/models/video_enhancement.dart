import 'dart:convert';
import 'dart:math' as math;

enum VideoEnhancementMode {
  natural('Natural'),
  cinema('Cinema'),
  vivid('Vivid'),
  warm('Warm'),
  cool('Cool'),
  night('Night'),
  custom('Custom');

  const VideoEnhancementMode(this.label);
  final String label;
}

/// Non-destructive playback rendering enhancement parameters.
/// Operates strictly inside the rendering pipeline (never modifies source files).
class VideoEnhancementSettings {
  const VideoEnhancementSettings({
    this.mode = VideoEnhancementMode.natural,
    this.brightness = 0.0, // -1.0 .. 1.0
    this.contrast = 0.0, // -1.0 .. 1.0
    this.saturation = 0.0, // -1.0 .. 1.0
    this.hue = 0.0, // -180 .. 180 degrees
    this.gamma = 0.0, // -1.0 .. 1.0
    this.sharpness = 0.0, // 0.0 .. 1.0
    this.temperature = 0.0, // -1.0 (cool) .. 1.0 (warm)
    this.tint = 0.0, // -1.0 (green) .. 1.0 (magenta)
    this.hdrToneMapping = true,
    this.hardwareAcceleration = true,
  });

  final VideoEnhancementMode mode;
  final double brightness;
  final double contrast;
  final double saturation;
  final double hue;
  final double gamma;
  final double sharpness;
  final double temperature;
  final double tint;
  final bool hdrToneMapping;
  final bool hardwareAcceleration;

  static VideoEnhancementSettings preset(VideoEnhancementMode mode) {
    return switch (mode) {
      VideoEnhancementMode.natural => const VideoEnhancementSettings(),
      VideoEnhancementMode.cinema => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.cinema,
          brightness: -0.04,
          contrast: 0.14,
          saturation: 0.08,
          gamma: 0.06,
          temperature: 0.12,
          sharpness: 0.15,
        ),
      VideoEnhancementMode.vivid => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.vivid,
          brightness: 0.05,
          contrast: 0.22,
          saturation: 0.32,
          sharpness: 0.28,
        ),
      VideoEnhancementMode.warm => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.warm,
          temperature: 0.38,
          tint: 0.04,
          saturation: 0.08,
        ),
      VideoEnhancementMode.cool => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.cool,
          temperature: -0.35,
          tint: -0.05,
          contrast: 0.08,
        ),
      VideoEnhancementMode.night => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.night,
          brightness: -0.18,
          contrast: -0.08,
          saturation: -0.12,
          temperature: 0.48,
          gamma: 0.18,
        ),
      VideoEnhancementMode.custom => const VideoEnhancementSettings(
          mode: VideoEnhancementMode.custom,
        ),
    };
  }

  VideoEnhancementSettings copyWith({
    VideoEnhancementMode? mode,
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
    double? gamma,
    double? sharpness,
    double? temperature,
    double? tint,
    bool? hdrToneMapping,
    bool? hardwareAcceleration,
  }) {
    return VideoEnhancementSettings(
      mode: mode ?? this.mode,
      brightness: (brightness ?? this.brightness).clamp(-1.0, 1.0),
      contrast: (contrast ?? this.contrast).clamp(-1.0, 1.0),
      saturation: (saturation ?? this.saturation).clamp(-1.0, 1.0),
      hue: (hue ?? this.hue).clamp(-180.0, 180.0),
      gamma: (gamma ?? this.gamma).clamp(-1.0, 1.0),
      sharpness: (sharpness ?? this.sharpness).clamp(0.0, 1.0),
      temperature: (temperature ?? this.temperature).clamp(-1.0, 1.0),
      tint: (tint ?? this.tint).clamp(-1.0, 1.0),
      hdrToneMapping: hdrToneMapping ?? this.hdrToneMapping,
      hardwareAcceleration: hardwareAcceleration ?? this.hardwareAcceleration,
    );
  }

  /// Builds a 4x5 Flutter ColorFilter matrix for real-time rendering preview
  /// covering brightness, contrast, saturation, hue, gamma bias, temperature, and tint.
  List<double> toColorMatrix() {
    final c = (1.0 + contrast * 0.7).clamp(0.2, 2.2);
    final b = brightness * 80.0 + gamma * 30.0;
    final t = (1.0 - c) * 128.0 + b;

    final s = (1.0 + saturation).clamp(0.0, 2.5);
    const rw = 0.2126;
    const gw = 0.7152;
    const bw = 0.0722;

    // Saturation + contrast combined diagonal matrix
    var rR = (rw * (1 - s) + s) * c;
    var rG = (gw * (1 - s)) * c;
    var rB = (bw * (1 - s)) * c;
    var gR = (rw * (1 - s)) * c;
    var gG = (gw * (1 - s) + s) * c;
    var gB = (bw * (1 - s)) * c;
    var bR = (rw * (1 - s)) * c;
    var bG = (gw * (1 - s)) * c;
    var bB = (bw * (1 - s) + s) * c;

    // Hue rotation around luminance axis
    if (hue.abs() > 0.01) {
      final rad = hue * math.pi / 180.0;
      final cosA = math.cos(rad);
      final sinA = math.sin(rad);
      final h00 = 0.213 + cosA * 0.787 - sinA * 0.213;
      final h01 = 0.715 - cosA * 0.715 - sinA * 0.715;
      final h02 = 0.072 - cosA * 0.072 + sinA * 0.928;
      final h10 = 0.213 - cosA * 0.213 + sinA * 0.143;
      final h11 = 0.715 + cosA * 0.285 + sinA * 0.140;
      final h12 = 0.072 - cosA * 0.072 - sinA * 0.283;
      final h20 = 0.213 - cosA * 0.213 - sinA * 0.787;
      final h21 = 0.715 - cosA * 0.715 + sinA * 0.715;
      final h22 = 0.072 + cosA * 0.928 + sinA * 0.072;

      final nrR = h00 * rR + h01 * gR + h02 * bR;
      final nrG = h00 * rG + h01 * gG + h02 * bG;
      final nrB = h00 * rB + h01 * gB + h02 * bB;
      final ngR = h10 * rR + h11 * gR + h12 * bR;
      final ngG = h10 * rG + h11 * gG + h12 * bG;
      final ngB = h10 * rB + h11 * gB + h12 * bB;
      final nbR = h20 * rR + h21 * gR + h22 * bR;
      final nbG = h20 * rG + h21 * gG + h22 * bG;
      final nbB = h20 * rB + h21 * gB + h22 * bB;

      rR = nrR;
      rG = nrG;
      rB = nrB;
      gR = ngR;
      gG = ngG;
      gB = ngB;
      bR = nbR;
      bG = nbG;
      bB = nbB;
    }

    // Temperature (red vs blue balance) and tint (green vs magenta balance)
    final rBias = temperature * 28.0 + tint * 10.0;
    final gBias = -tint * 20.0;
    final bBias = -temperature * 28.0 + tint * 10.0;

    return [
      rR, rG, rB, 0, t + rBias,
      gR, gG, gB, 0, t + gBias,
      bR, bG, bB, 0, t + bBias,
      0, 0, 0, 1, 0,
    ];
  }

  /// Converts enhancement settings to libmpv property values (-100..100).
  Map<String, String> toMpvProperties() {
    return {
      'brightness': (brightness * 100).round().toString(),
      'contrast': (contrast * 100).round().toString(),
      'saturation': (saturation * 100).round().toString(),
      'hue': (hue / 1.8).round().toString(),
      'gamma': (gamma * 100).round().toString(),
      'sharpen': sharpness.toStringAsFixed(2),
      'hwdec': hardwareAcceleration ? 'auto-safe' : 'no',
      'tone-mapping': hdrToneMapping ? 'bt.2390' : 'clip',
    };
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
        'hue': hue,
        'gamma': gamma,
        'sharpness': sharpness,
        'temperature': temperature,
        'tint': tint,
        'hdrToneMapping': hdrToneMapping,
        'hardwareAcceleration': hardwareAcceleration,
      };

  factory VideoEnhancementSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String? ?? 'natural';
    final mode = VideoEnhancementMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => VideoEnhancementMode.natural,
    );
    return VideoEnhancementSettings(
      mode: mode,
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 0.0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 0.0,
      hue: (json['hue'] as num?)?.toDouble() ?? 0.0,
      gamma: (json['gamma'] as num?)?.toDouble() ?? 0.0,
      sharpness: (json['sharpness'] as num?)?.toDouble() ?? 0.0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      tint: (json['tint'] as num?)?.toDouble() ?? 0.0,
      hdrToneMapping: json['hdrToneMapping'] as bool? ?? true,
      hardwareAcceleration: json['hardwareAcceleration'] as bool? ?? true,
    );
  }

  String encode() => jsonEncode(toJson());
}
