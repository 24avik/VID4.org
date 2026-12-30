import 'package:flutter_test/flutter_test.dart';
import 'package:vid4_player/core/utils/formatters.dart';
import 'package:vid4_player/domain/models/app_models.dart';
import 'package:vid4_player/domain/models/audio_dsp_settings.dart';
import 'package:vid4_player/domain/models/video_enhancement.dart';

void main() {
  test('VideoEnhancementSettings builds valid 4x5 color matrix and mpv properties', () {
    final cinema = VideoEnhancementSettings.preset(VideoEnhancementMode.cinema);
    final matrix = cinema.toColorMatrix();
    expect(matrix.length, 20);
    expect(matrix[18], 1.0); // alpha diagonal

    final props = cinema.toMpvProperties();
    expect(props['hwdec'], 'auto-safe');
    expect(props['tone-mapping'], 'bt.2390');
    expect(props['contrast'], '14');
  });

  test('AudioDspSettings uses universal equalizer-only lavfi, Nyquist guards, and native headroom volume', () {
    const base = AudioDspSettings();
    expect(base.safeDirectAudio, isFalse);
    expect(base.limiterEnabled, isTrue);

    final dsp = base.applyPreset(EqPreset.builtIn.firstWhere((p) => p.name == 'Deep Bass'));
    expect(dsp.bands10.length, 10);
    expect(dsp.bands20.length, 20);
    expect(dsp.effectivePreampDb, lessThan(0.0)); // automatic headroom attenuation
    expect(dsp.effectivePlaybackVolume(100.0), lessThan(100.0)); // applied natively via volume
    expect(dsp.effectivePlaybackVolume(200.0), lessThanOrEqualTo(185.0)); // soft ceiling when boosted

    final filterChain = dsp
        .copyWith(
          use20Bands: true,
          bassBoost: 0.5,
          virtualSurround: 0.3,
          stereoBalance: 0.4,
          loudnessNormalization: true,
        )
        .toMpvAudioFilterChain(sampleRateHz: 48000, channelCount: 2);
    expect(filterChain, startsWith('lavfi=['));
    expect(filterChain, contains('equalizer=f='));
    expect(filterChain, contains(':c=FL'));
    // Must NEVER emit filters stripped from media_kit_libs_android_video libmpv.so:
    for (final forbidden in ['volume=', 'bass=', 'extrastereo=', 'dynaudnorm=', 'alimiter=', 'pan=']) {
      expect(filterChain.contains(forbidden), isFalse, reason: 'Unexpected missing filter: $forbidden');
    }

    // Bypass mode emits an empty filter chain and preserves raw volume.
    final bypassed = dsp.copyWith(safeDirectAudio: true);
    expect(bypassed.toMpvAudioFilterChain(), isEmpty);
    expect(bypassed.effectivePlaybackVolume(120.0), 120.0);

    // Low sample-rate voice notes skip bands >= sampleRate * 0.45 and mono skips :c=FL/:c=FR.
    final lowSrChain = dsp
        .copyWith(stereoBalance: 0.5)
        .toMpvAudioFilterChain(sampleRateHz: 16000, channelCount: 1);
    expect(lowSrChain, isNot(contains('f=8000')));
    expect(lowSrChain, isNot(contains('f=16000')));
    expect(lowSrChain, isNot(contains('f=10000')));
    expect(lowSrChain, isNot(contains(':c=FL')));

    // Minimal 5-band core fallback emits at most 5 equalizer nodes.
    final minimal = dsp.toMpvAudioFilterChain(minimalFallback: true);
    final eqMatches = RegExp(r'equalizer=').allMatches(minimal).length;
    expect(eqMatches, inInclusiveRange(1, 5));

    // When flat/balanced with only loudnessNormalization, af stays empty (handled natively).
    expect(
      const AudioDspSettings(loudnessNormalization: true).toMpvAudioFilterChain(forceLimiter: true),
      isEmpty,
    );
  });

  test('LyricLine parses LRC timestamps sorted ascending', () {
    final parsed = LyricLine.parseLrc('[00:12.50]Second\n[00:02.00]First\nBad line');
    expect(parsed.length, 2);
    expect(parsed.first.text, 'First');
    expect(parsed.last.timestamp, const Duration(seconds: 12, milliseconds: 500));
  });

  test('PrivatePinHelper hashes with PBKDF2, verifies legacy SHA-256, and flags weak PINs', () {
    final salt = PrivatePinHelper.generateSalt();
    final hash = PrivatePinHelper.hashPin('482917', salt);
    expect(hash, startsWith('pbkdf2_sha256\$'));
    expect(PrivatePinHelper.needsUpgrade(hash), isFalse);
    expect(PrivatePinHelper.verifyPin('482917', hash), isTrue);
    expect(PrivatePinHelper.verifyPin('999999', hash), isFalse);

    // Legacy v1 compatibility (`salt$sha256`) triggers upgrade flag
    const legacyHash = 'abc\$4710e6b4628c1497461f9a0d2f0f1df4c0949c007cb1b92023823d2d3bc9d669';
    expect(PrivatePinHelper.needsUpgrade(legacyHash), isTrue);
    expect(PrivatePinHelper.verifyPin('0000', legacyHash), isFalse);

    expect(PrivatePinHelper.isWeakPin('1234'), isTrue);
    expect(PrivatePinHelper.isWeakPin('000000'), isTrue);
    expect(PrivatePinHelper.isWeakPin('654321'), isTrue);
    expect(PrivatePinHelper.isWeakPin('482917'), isFalse);
  });

  test('Formatters handle durations, file sizes, and quality badges', () {
    expect(Formatters.duration(3723000), '1:02:03');
    expect(Formatters.fileSize(1024 * 1024 * 5), '5.0 MB');
    expect(Formatters.qualityBadge(3840, 2160), '4K');
    expect(Formatters.qualityBadge(1920, 1080), 'FHD');
  });
}
