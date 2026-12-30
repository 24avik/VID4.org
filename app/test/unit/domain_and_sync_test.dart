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

  test('AudioDspSettings interpolates 10->20 bands, defaults to safe direct output, and builds lavfi when enabled', () {
    final dsp = const AudioDspSettings().applyPreset(EqPreset.builtIn.firstWhere((p) => p.name == 'Deep Bass'));
    expect(dsp.bands10.length, 10);
    expect(dsp.bands20.length, 20);
    expect(dsp.effectivePreampDb, lessThan(0.0)); // automatic headroom attenuation
    expect(dsp.toMpvAudioFilterChain(), isEmpty); // safe direct mode prevents silent filter errors by default

    final filterChain = dsp
        .copyWith(
          safeDirectAudio: false,
          limiterEnabled: true,
          use20Bands: true,
          bassBoost: 0.5,
          virtualSurround: 0.3,
        )
        .toMpvAudioFilterChain();
    expect(filterChain, startsWith('lavfi=['));
    expect(filterChain, contains('equalizer=f='));
    expect(filterChain, contains('alimiter=limit=0.94'));

    // When volume boost > 100%, soft limiter protects speakers even in safeDirectAudio mode.
    final boostChain = const AudioDspSettings().toMpvAudioFilterChain(forceLimiter: true);
    expect(boostChain, 'lavfi=[alimiter=limit=0.94:attack=5:release=50]');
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
