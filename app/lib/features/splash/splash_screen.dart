import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_providers.dart';
import '../widgets/ui_kit.dart';

/// Seamless AMOLED launch screen aligned 1:1 with Android's native 84dp vector splash
/// on #000000 so cold start has zero jump, zero flash, and crisp loading feedback.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const double _markSize = 84;
  static const Duration _animDuration = Duration(milliseconds: 1050);
  static const Duration _holdDuration = Duration(milliseconds: 1120);

  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: _animDuration,
  );
  Timer? _navTimer;
  bool _navigated = false;
  bool _started = false;
  bool _warmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _ctrl.value = 1.0;
      _navTimer = Timer(const Duration(milliseconds: 220), _goHome);
    } else {
      _ctrl.forward();
      _navTimer = Timer(_holdDuration, _goHome);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _warmUpSafely();
    });
  }

  /// Non-blocking warmup when mounted inside the app's ProviderScope so Home renders
  /// with theme, preferences, DSP, and stats already hydrated without blocking frame 1.
  void _warmUpSafely() {
    if (_warmed) return;
    _warmed = true;
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      container.read(themeModeProvider);
      container.read(appPreferencesProvider);
      container.read(audioDspProvider);
      container.read(mediaStatsProvider);
      container.read(allVideosProvider);
      container.read(allAudioProvider);
    } catch (_) {
      // Safe no-op in isolated tests without a ProviderScope.
    }
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      if (container.read(externalLaunchActiveProvider)) {
        _navigated = true;
        return;
      }
    } catch (_) {}
    try {
      final currentPath = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
      if (currentPath != '/splash') {
        _navigated = true;
        return;
      }
    } catch (_) {}
    _navigated = true;
    try {
      context.go('/home');
    } catch (_) {}
  }

  double _wavePulse(double t, double start, double span, double amp) {
    final local = ((t - start) / span).clamp(0.0, 1.0);
    if (local <= 0.0 || local >= 1.0) return 1.0;
    return 1.0 + amp * math.sin(local * math.pi * 2.0) * (1.0 - local * 0.35);
  }

  String _phaseLabel(double t) {
    if (t < 0.38) return 'Starting engine';
    if (t < 0.78) return 'Loading library';
    return 'Ready';
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppTheme.amoledBg,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    final labelProgress = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.12, 0.52, curve: Curves.easeOutCubic),
    );
    final footerProgress = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.20, 0.60, curve: Curves.easeOutCubic),
    );
    final sweepProgress = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.04, 0.96, curve: Curves.easeInOutCubic),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AppTheme.amoledBg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Exact physical screen center (outside SafeArea) to match Android's native splash 1:1.
            Center(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, _) {
                  final t = _ctrl.value;
                  final ringT = const Interval(0.04, 0.72, curve: Curves.easeOutCubic).transform(t);
                  final ringAlpha = (1.0 - ringT) * 0.28 * (t > 0.01 ? 1.0 : 0.0);
                  final ringSize = _markSize + 10 + ringT * 40;
                  final barScales = <double>[
                    _wavePulse(t, 0.04, 0.50, -0.18),
                    _wavePulse(t, 0.14, 0.52, 0.24),
                    _wavePulse(t, 0.24, 0.52, 0.42),
                  ];

                  return SizedBox(
                    width: _markSize + 54,
                    height: _markSize + 54,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (ringAlpha > 0.005)
                          Container(
                            width: ringSize,
                            height: ringSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(ringSize * 0.28),
                              border: Border.all(
                                color: AppTheme.accent.withValues(alpha: ringAlpha),
                                width: 1.0,
                              ),
                            ),
                          ),
                        MediaFlowLogo(
                          size: _markSize,
                          barScales: barScales,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Wordmark anchored directly beneath the dead-center emblem.
            Center(
              child: AnimatedBuilder(
                animation: labelProgress,
                builder: (_, child) {
                  final p = labelProgress.value;
                  return Opacity(
                    opacity: p,
                    child: Transform.translate(
                      offset: Offset(0, 74 + (1.0 - p) * 10),
                      child: child,
                    ),
                  );
                },
                child: const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Vid4',
                        style: TextStyle(
                          color: Color(0xFFF4F4F5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '.org',
                        style: TextStyle(
                          color: Color(0xFFC4C4CC),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
                ),
              ),
            ),

            // Minimal bottom loading rail & status inside SafeArea.
            SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30, left: 24, right: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([footerProgress, sweepProgress]),
                        builder: (_, _) {
                          final progress = sweepProgress.value.clamp(0.06, 1.0);
                          return Opacity(
                            opacity: footerProgress.value,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _phaseLabel(_ctrl.value),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF71717A),
                                    letterSpacing: 0.35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  key: const ValueKey('splash_progress_bar'),
                                  width: 128,
                                  height: 3.0,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E24),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: progress,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppTheme.accentDeep,
                                            AppTheme.accent,
                                            Color(0xFFFB7185),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      FadeTransition(
                        opacity: footerProgress,
                        child: const Text(
                          'Offline Video & Audio',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF8E8E99),
                            letterSpacing: 0.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
