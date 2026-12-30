import 'package:intl/intl.dart';

/// Display formatting utilities for durations, file sizes, resolutions, and dates.
class Formatters {
  static final DateFormat _dateFmt = DateFormat('MMM d, yyyy');

  static String duration(int ms) {
    if (ms <= 0) return '0:00';
    final totalSeconds = ms ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  static String durationFromDuration(Duration d) => duration(d.inMilliseconds);

  static String fileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unitIdx = 0;
    while (value >= 1024 && unitIdx < units.length - 1) {
      value /= 1024;
      unitIdx++;
    }
    return unitIdx == 0
        ? '${value.toInt()} ${units[unitIdx]}'
        : '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unitIdx]}';
  }

  static String resolution(int width, int height) {
    if (width <= 0 || height <= 0) return 'Unknown';
    return '$width × $height';
  }

  static String qualityBadge(int width, int height) {
    final maxDim = width > height ? width : height;
    if (maxDim >= 7680) return '8K';
    if (maxDim >= 3840) return '4K';
    if (maxDim >= 2560) return '2K';
    if (maxDim >= 1920) return 'FHD';
    if (maxDim >= 1280) return 'HD';
    if (maxDim > 0) return 'SD';
    return '';
  }

  static String date(int epochMs) {
    if (epochMs <= 0) return '—';
    return _dateFmt.format(DateTime.fromMillisecondsSinceEpoch(epochMs));
  }

  static String relativeTime(int epochMs) {
    if (epochMs <= 0) return 'Never';
    final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(epochMs));
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date(epochMs);
  }
}
