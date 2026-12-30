/// Supported media formats, enhancement presets, and EQ frequency definitions.
class MediaFormats {
  static const List<String> videoExtensions = [
    'mp4', 'mkv', 'avi', 'mov', 'webm', 'flv', 'ts', 'm4v', '3gp',
  ];

  static const List<String> audioExtensions = [
    'mp3', 'aac', 'm4a', 'flac', 'wav', 'ogg', 'opus', 'wma', 'alac', 'aiff', 'amr', 'ape',
  ];

  static const List<String> subtitleExtensions = [
    'srt', 'ass', 'ssa', 'vtt',
  ];

  static const List<double> playbackSpeeds = [
    0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0, 4.0,
  ];

  static const List<int> eq10BandFrequencies = [
    31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000,
  ];

  static const List<int> eq20BandFrequencies = [
    20, 31, 45, 62, 90, 125, 180, 250, 355, 500,
    710, 1000, 1400, 2000, 2800, 4000, 5600, 8000, 11200, 16000,
  ];

  static bool isVideo(String ext) => videoExtensions.contains(ext.toLowerCase().replaceAll('.', ''));
  static bool isAudio(String ext) => audioExtensions.contains(ext.toLowerCase().replaceAll('.', ''));
  static bool isSubtitle(String ext) => subtitleExtensions.contains(ext.toLowerCase().replaceAll('.', ''));

  static String formatFreqLabel(int hz) {
    if (hz >= 1000) {
      final k = hz / 1000;
      return k == k.roundToDouble() ? '${k.toInt()}k' : '${k.toStringAsFixed(1)}k';
    }
    return '$hz';
  }
}
