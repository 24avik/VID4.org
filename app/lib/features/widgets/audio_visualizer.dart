import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

/// Calm single-accent audio bar visualizer.
class AudioVisualizer extends StatelessWidget {
  const AudioVisualizer({
    super.key,
    required this.bars,
    this.height = 44,
    this.accentColor = AppTheme.accent,
  });

  final List<double> bars;
  final double height;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _VisualizerPainter(
          bars: bars.isEmpty ? List<double>.filled(24, 0.12) : bars,
          color: accentColor,
        ),
      ),
    );
  }
}

class _VisualizerPainter extends CustomPainter {
  _VisualizerPainter({required this.bars, required this.color});

  final List<double> bars;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final count = bars.length;
    if (count == 0) return;
    const gap = 4.0;
    final barWidth = ((size.width - gap * (count - 1)) / count).clamp(2.5, 8.0);
    final totalWidth = barWidth * count + gap * (count - 1);
    final startX = (size.width - totalWidth) / 2;
    final paint = Paint()..color = color.withValues(alpha: 0.85);

    for (var i = 0; i < count; i++) {
      final level = bars[i].clamp(0.08, 1.0);
      final barHeight = level * size.height;
      final x = startX + i * (barWidth + gap);
      final top = (size.height - barHeight) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, barWidth, barHeight),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VisualizerPainter oldDelegate) => oldDelegate.bars != bars;
}
