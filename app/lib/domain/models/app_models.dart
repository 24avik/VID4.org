import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

enum AspectRatioMode {
  fit('Fit'),
  fill('Fill'),
  crop('Crop'),
  stretch('Stretch'),
  original('Original');

  const AspectRatioMode(this.label);
  final String label;
}

enum RepeatMode {
  off,
  all,
  one,
}

/// Hardened PIN hashing for the Private/Hidden folder vault using
/// PBKDF2-HMAC-SHA256 (20,000 rounds, 16-byte CSPRNG salt, constant-time compare).
/// Remains backwards-compatible with legacy single-pass `salt$sha256` hashes so
/// existing vaults can verify and transparently upgrade on next unlock.
class PrivatePinHelper {
  static const int pbkdf2Iterations = 20000;
  static const int _keyLengthBytes = 32;
  static const String _v2Prefix = 'pbkdf2_sha256';

  static String generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, String salt, {int iterations = pbkdf2Iterations}) {
    final derived = _pbkdf2HmacSha256(
      password: utf8.encode('vid4::vault::$pin'),
      salt: utf8.encode(salt),
      iterations: iterations,
      dkLen: _keyLengthBytes,
    );
    return '$_v2Prefix\$$iterations\$$salt\$${base64UrlEncode(derived)}';
  }

  static bool needsUpgrade(String storedHash) => !storedHash.startsWith('$_v2Prefix\$');

  static bool verifyPin(String pin, String storedHash) {
    final parts = storedHash.split('\$');
    String expected;
    if (parts.length == 4 && parts[0] == _v2Prefix) {
      final rounds = int.tryParse(parts[1]);
      if (rounds == null || rounds < 1000 || rounds > 500000) return false;
      expected = hashPin(pin, parts[2], iterations: rounds);
    } else if (parts.length == 2) {
      // Legacy v1 compatibility (`salt$sha256Hex`)
      final digest = sha256.convert(utf8.encode('${parts[0]}::vid4::$pin'));
      expected = '${parts[0]}\$${digest.toString()}';
    } else {
      return false;
    }
    return _constantTimeEquals(expected, storedHash);
  }

  /// Flags trivially guessable PINs (all same digits, sequential runs, common defaults).
  static bool isWeakPin(String pin) {
    if (pin.length < 4) return true;
    const blocked = {
      '0000', '1111', '2222', '3333', '4444', '5555', '6666', '7777', '8888', '9999',
      '1234', '4321', '0123', '3210', '1212', '2580', '1004', '2000',
      '000000', '111111', '123456', '654321', '123123', '012345', '543210', '112233',
    };
    if (blocked.contains(pin)) return true;
    final allSame = pin.codeUnits.every((c) => c == pin.codeUnitAt(0));
    if (allSame) return true;
    var ascending = true;
    var descending = true;
    for (var i = 1; i < pin.length; i++) {
      final diff = pin.codeUnitAt(i) - pin.codeUnitAt(i - 1);
      if (diff != 1) ascending = false;
      if (diff != -1) descending = false;
    }
    return ascending || descending;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static List<int> _pbkdf2HmacSha256({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int dkLen,
  }) {
    final hmac = Hmac(sha256, password);
    const hLen = 32;
    final blocks = (dkLen / hLen).ceil();
    final out = <int>[];
    for (var block = 1; block <= blocks; block++) {
      final saltWithIndex = <int>[
        ...salt,
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ];
      var u = hmac.convert(saltWithIndex).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      out.addAll(t);
    }
    return out.sublist(0, dkLen);
  }
}

class InaccessibleLocation {
  const InaccessibleLocation({
    required this.location,
    required this.reason,
  });

  final String location;
  final String reason;
}

enum MediaSortOption {
  name('Name'),
  date('Date'),
  duration('Duration'),
  size('Size');

  const MediaSortOption(this.label);
  final String label;
}

enum AppThemeMode {
  amoledViolet('AMOLED Violet'),
  darkCharcoal('Dark Charcoal'),
  light('Light');

  const AppThemeMode(this.label);
  final String label;
}

enum VideoBackgroundMode {
  pause('Pause on exit', 'Pauses video when pressing Back or leaving the app'),
  miniPlayer('Mini-player', 'Shrinks video into the in-app floating bar'),
  backgroundAudio('Background audio', 'Continues audio with status bar controls');

  const VideoBackgroundMode(this.label, this.description);
  final String label;
  final String description;
}
