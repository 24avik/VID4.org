import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

/// Precision geometric Vid4.org mark: matte #E11D48 squircle with three optically
/// balanced white flow bars forming a forward play silhouette. Infinitely sharp at every DPI.
class MediaFlowLogo extends StatelessWidget {
  const MediaFlowLogo({
    super.key,
    this.size = 28,
    this.glow = false,
    this.barScales,
  });

  final double size;
  final bool glow;
  final List<double>? barScales;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MediaFlowMarkPainter(barScales: barScales),
      ),
    );
  }
}

class _MediaFlowMarkPainter extends CustomPainter {
  const _MediaFlowMarkPainter({this.barScales});

  final List<double>? barScales;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bgPaint = Paint()
      ..color = AppTheme.accent
      ..style = PaintingStyle.fill;
    final fgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.26)),
      bgPaint,
    );

    // Exact symmetric 100×100 grid: x centers 33 / 50 / 67, width 11.2, heights 48 / 32 / 16.
    const specs = [
      (cx: 0.33, halfH: 0.24),
      (cx: 0.50, halfH: 0.16),
      (cx: 0.67, halfH: 0.08),
    ];
    final barW = s * 0.112;
    final radius = Radius.circular(barW / 2);

    for (var i = 0; i < specs.length; i++) {
      final scale = (barScales != null && i < barScales!.length) ? barScales![i] : 1.0;
      final hh = (s * specs[i].halfH * scale).clamp(barW * 0.5, s * 0.34);
      final left = s * specs[i].cx - barW / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, s * 0.5 - hh, left + barW, s * 0.5 + hh),
          radius,
        ),
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_MediaFlowMarkPainter oldDelegate) {
    final a = oldDelegate.barScales;
    final b = barScales;
    if (identical(a, b)) return false;
    if (a == null || b == null || a.length != b.length) return true;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 0.001) return true;
    }
    return false;
  }
}

/// Minimal AppBar title: crisp typography, small clean mark only on Home wordmark.
class MediaFlowAppBarTitle extends StatelessWidget {
  const MediaFlowAppBarTitle({
    super.key,
    required this.title,
    this.logoSize = 24,
    this.isWordmark = false,
  });

  final String title;
  final double logoSize;
  final bool isWordmark;

  @override
  Widget build(BuildContext context) {
    if (!isWordmark) {
      return Text(
        title,
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MediaFlowLogo(size: logoSize),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Vid4.org',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

/// Minimal flat primary button using the single app accent color.
class GlowPillButton extends StatelessWidget {
  const GlowPillButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.height = 42,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onPressed,
        icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(label),
      ),
    );
  }
}

/// Uniform minimal monochrome icon container — zero rainbow colors or gradients.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 38,
    this.iconSize = 19,
    this.radius = 10,
    this.accent = false,
  });

  final IconData icon;
  final Color? color;
  final double size;
  final double iconSize;
  final double radius;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = accent ? AppTheme.accent : scheme.onSurface;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent ? AppTheme.accent.withValues(alpha: 0.14) : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: fg, size: iconSize),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.animation, required super.child});
  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShimmerScope>()?.animation;
  }

  @override
  bool updateShouldNotify(covariant _ShimmerScope oldWidget) =>
      oldWidget.animation != animation;
}

/// Synchronizes every nested [ShimmerBox] onto a single shared 60fps sweep ticker
/// so loading screens look cohesive and never spin up redundant animation controllers.
class ShimmerGroup extends StatefulWidget {
  const ShimmerGroup({super.key, required this.child});
  final Widget child;

  @override
  State<ShimmerGroup> createState() => _ShimmerGroupState();
}

class _ShimmerGroupState extends State<ShimmerGroup> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShimmerScope(animation: _ctrl, child: widget.child);
}

/// Calm neutral shadow-shimmer skeleton box synchronized with any enclosing [ShimmerGroup].
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 10,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox> with SingleTickerProviderStateMixin {
  AnimationController? _localCtrl;

  @override
  void dispose() {
    _localCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shared = _ShimmerScope.maybeOf(context);
    final anim = shared ??
        (_localCtrl ??= AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1350),
        )..repeat());

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF141418) : const Color(0xFFEBEBEE);
    final hi = isDark ? const Color(0xFF23232B) : const Color(0xFFF7F7FA);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : Colors.black.withValues(alpha: 0.04);

    return AnimatedBuilder(
      animation: anim,
      builder: (_, _) {
        final shift = anim.value * 2.6 - 0.8;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: border, width: 0.6),
            boxShadow: isDark
                ? const []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
            gradient: LinearGradient(
              begin: Alignment(shift - 0.65, -0.15),
              end: Alignment(shift + 0.65, 0.15),
              colors: [base, hi, base],
            ),
          ),
        );
      },
    );
  }
}

class VideoGridShimmer extends StatelessWidget {
  const VideoGridShimmer({super.key, this.itemCount = 6});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileW = ((constraints.maxWidth - 32 - 12) / 2).clamp(120.0, 420.0);
          final thumbH = tileW * 9 / 16;
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              mainAxisExtent: thumbH + 46,
            ),
            itemCount: itemCount,
            itemBuilder: (_, _) => const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ShimmerBox(height: 100, radius: 12),
                ),
                SizedBox(height: 8),
                ShimmerBox(height: 12, radius: 6),
                SizedBox(height: 6),
                ShimmerBox(width: 96, height: 10, radius: 5),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MediaListShimmer extends StatelessWidget {
  const MediaListShimmer({super.key, this.itemCount = 7});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const Row(
          children: [
            ShimmerBox(width: 56, height: 56, radius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(height: 13, radius: 6),
                  SizedBox(height: 8),
                  ShimmerBox(width: 140, height: 10, radius: 5),
                ],
              ),
            ),
            SizedBox(width: 12),
            ShimmerBox(width: 24, height: 24, radius: 8),
          ],
        ),
      ),
    );
  }
}

class FolderListShimmer extends StatelessWidget {
  const FolderListShimmer({super.key, this.itemCount = 6});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: Column(
        children: [
          for (var i = 0; i < itemCount; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  ShimmerBox(width: 48, height: 48, radius: 12),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 160, height: 13, radius: 6),
                        SizedBox(height: 8),
                        ShimmerBox(width: 110, height: 10, radius: 5),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class TrashListShimmer extends StatelessWidget {
  const TrashListShimmer({super.key, this.itemCount = 5});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => const Row(
          children: [
            ShimmerBox(width: 58, height: 46, radius: 10),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(height: 13, radius: 6),
                  SizedBox(height: 7),
                  ShimmerBox(width: 120, height: 10, radius: 5),
                ],
              ),
            ),
            SizedBox(width: 10),
            ShimmerBox(width: 32, height: 32, radius: 16),
            SizedBox(width: 6),
            ShimmerBox(width: 32, height: 32, radius: 16),
          ],
        ),
      ),
    );
  }
}

/// Minimal 3-bar active indicator using the single app accent color.
class MiniEqIndicator extends StatefulWidget {
  const MiniEqIndicator({
    super.key,
    this.isPlaying = true,
    this.color = AppTheme.accent,
    this.size = 16,
  });

  final bool isPlaying;
  final Color color;
  final double size;

  @override
  State<MiniEqIndicator> createState() => _MiniEqIndicatorState();
}

class _MiniEqIndicatorState extends State<MiniEqIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant MiniEqIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.isPlaying && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (i) {
              final t = _ctrl.value * math.pi * 2 + i * 1.6;
              final h = widget.isPlaying
                  ? (0.28 + 0.68 * (0.5 + 0.5 * math.sin(t))) * widget.size
                  : 0.30 * widget.size;
              return Container(
                width: widget.size * 0.22,
                height: h,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Precision circular storage-scan dial with a full recessed track, subtle
/// concentric inner hairline, smooth rotating tapered arc while scanning, and
/// optional category breakdown arcs once complete.
class RadarScanVisualizer extends StatefulWidget {
  const RadarScanVisualizer({
    super.key,
    required this.isScanning,
    this.completedIcon = Icons.check_rounded,
    this.scanningIcon = Icons.storage_rounded,
    this.accentColor = AppTheme.accent,
    this.size = 76,
    this.segments = const [],
  });

  final bool isScanning;
  final IconData completedIcon;
  final IconData scanningIcon;
  final Color accentColor;
  final double size;

  /// Optional normalized fractions (0..1) drawn around the ring when not scanning.
  /// First segment uses [AppTheme.accent]; remaining segments use monochrome grays.
  final List<double> segments;

  @override
  State<RadarScanVisualizer> createState() => _RadarScanVisualizerState();
}

class _RadarScanVisualizerState extends State<RadarScanVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isScanning) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant RadarScanVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!widget.isScanning && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final trackColor = isDark ? const Color(0xFF232329) : const Color(0xFFE4E4E7);
    final innerBg = isDark ? const Color(0xFF151519) : const Color(0xFFF4F4F6);
    final innerBorder = isDark ? const Color(0xFF2A2A32) : const Color(0xFFDCDCE2);
    final centerIcon = widget.isScanning ? widget.scanningIcon : widget.completedIcon;
    final hasIssues = !widget.isScanning && widget.segments.any((s) => s > 0.001);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _spin,
        builder: (_, child) => CustomPaint(
          painter: _PrecisionScanRingPainter(
            progress: _spin.value,
            isScanning: widget.isScanning,
            trackColor: trackColor,
            accentColor: widget.accentColor,
            innerBorder: innerBorder,
            segments: widget.segments,
            isDark: isDark,
          ),
          child: child,
        ),
        child: Center(
          child: Container(
            width: widget.size * 0.62,
            height: widget.size * 0.62,
            decoration: BoxDecoration(
              color: innerBg,
              shape: BoxShape.circle,
              border: Border.all(color: innerBorder.withValues(alpha: 0.7), width: 0.8),
            ),
            child: Icon(
              centerIcon,
              size: widget.size * 0.28,
              color: widget.isScanning
                  ? cs.onSurface
                  : (hasIssues ? AppTheme.accent : cs.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrecisionScanRingPainter extends CustomPainter {
  _PrecisionScanRingPainter({
    required this.progress,
    required this.isScanning,
    required this.trackColor,
    required this.accentColor,
    required this.innerBorder,
    required this.segments,
    required this.isDark,
  });

  final double progress;
  final bool isScanning;
  final Color trackColor;
  final Color accentColor;
  final Color innerBorder;
  final List<double> segments;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 4.2;
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Full recessed base track so the arc never floats in empty space
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (isScanning) {
      final startAngle = progress * math.pi * 2 - math.pi / 2;

      // Soft trailing wake arc for smooth physical feel
      canvas.drawArc(
        rect,
        startAngle - 0.55,
        1.15,
        false,
        Paint()
          ..color = accentColor.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );

      // Crisp leading active arc
      canvas.drawArc(
        rect,
        startAngle,
        1.05,
        false,
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    // Completed state: draw clean proportional breakdown ring if reclaimable items exist
    final total = segments.fold<double>(0.0, (a, b) => a + b.clamp(0.0, 1.0));
    if (total <= 0.001) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = isDark ? const Color(0xFF52525B) : const Color(0xFFA1A1AA)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      return;
    }

    final palette = [
      accentColor,
      isDark ? const Color(0xFFD4D4D8) : const Color(0xFF52525B),
      isDark ? const Color(0xFF71717A) : const Color(0xFFA1A1AA),
    ];
    var angle = -math.pi / 2;
    const gap = 0.10;
    final nonZeroCount = segments.where((s) => s > 0.005).length;
    final usableSweep = math.pi * 2 - (nonZeroCount > 1 ? gap * nonZeroCount : 0.0);

    for (var i = 0; i < segments.length; i++) {
      final s = segments[i].clamp(0.0, 1.0);
      if (s <= 0.005) continue;
      final sweep = math.max(0.08, (s / total) * usableSweep);
      canvas.drawArc(
        rect,
        angle,
        sweep,
        false,
        Paint()
          ..color = palette[i % palette.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      angle += sweep + (nonZeroCount > 1 ? gap : 0.0);
    }
  }

  @override
  bool shouldRepaint(covariant _PrecisionScanRingPainter old) {
    return (old.progress - progress).abs() > 0.003 ||
        old.isScanning != isScanning ||
        old.trackColor != trackColor ||
        old.accentColor != accentColor ||
        old.segments != segments ||
        old.isDark != isDark;
  }
}
