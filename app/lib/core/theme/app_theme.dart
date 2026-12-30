import 'package:material_ui/material_ui.dart';
import '../../domain/models/app_models.dart';

/// Vid4.org design tokens & ThemeData.
/// Calm, minimal monochrome UI with ONE consistent accent color throughout the app (#E11D48).
/// All three modes (AMOLED, Dark, Light) share the exact same builder so every TextStyle
/// and sub-theme matches structurally when switching themes at runtime.
class AppTheme {
  // Neutral dark foundations
  static const Color amoledBg = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF101013);
  static const Color amoledSurfaceHigh = Color(0xFF19191E);
  static const Color amoledCard = Color(0xFF101013);
  static const Color amoledBorder = Color(0xFF24242B);

  static const Color charcoalBg = Color(0xFF0D0D10);
  static const Color charcoalSurface = Color(0xFF151519);
  static const Color charcoalSurfaceHigh = Color(0xFF1E1E24);

  // Single consistent accent used across the entire app
  static const Color accent = Color(0xFFE11D48);
  static const Color accentMuted = Color(0xFFFB7185);
  static const Color accentDeep = Color(0xFFBE123C);

  // Backwards-compatible aliases mapped strictly to the SAME monochrome + single-accent schema
  static const Color brandRose = accent;
  static const Color brandRoseBright = accent;
  static const Color brandRoseDeep = accentDeep;
  static const Color electricViolet = accent;
  static const Color electricVioletBright = accent;
  static const Color electricVioletDeep = accentDeep;
  static const Color cyanAccent = Color(0xFFD4D4D8);
  static const Color successGreen = Color(0xFFD4D4D8);
  static const Color warningAmber = Color(0xFFA1A1AA);
  static const Color dangerRed = accent;

  static ThemeData build(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.amoledViolet => _buildUnified(
          brightness: Brightness.dark,
          background: amoledBg,
          surface: amoledSurface,
          surfaceHigh: amoledSurfaceHigh,
          border: amoledBorder,
          onSurface: const Color(0xFFF4F4F5),
          onSurfaceVariant: const Color(0xFF9898A3),
          inactiveSwitchTrack: const Color(0xFF232329),
          inactiveSwitchThumb: const Color(0xFFA1A1AA),
          inactiveTrack: const Color(0xFF27272E),
          dragHandleColor: Colors.white24,
        ),
      AppThemeMode.darkCharcoal => _buildUnified(
          brightness: Brightness.dark,
          background: charcoalBg,
          surface: charcoalSurface,
          surfaceHigh: charcoalSurfaceHigh,
          border: const Color(0xFF2A2A32),
          onSurface: const Color(0xFFF4F4F5),
          onSurfaceVariant: const Color(0xFF9898A3),
          inactiveSwitchTrack: const Color(0xFF272730),
          inactiveSwitchThumb: const Color(0xFFA1A1AA),
          inactiveTrack: const Color(0xFF2C2C36),
          dragHandleColor: Colors.white24,
        ),
      AppThemeMode.light => _buildUnified(
          brightness: Brightness.light,
          background: const Color(0xFFF7F7F8),
          surface: const Color(0xFFFFFFFF),
          surfaceHigh: const Color(0xFFF0F0F2),
          border: const Color(0xFFE4E4E7),
          onSurface: const Color(0xFF18181B),
          onSurfaceVariant: const Color(0xFF71717A),
          inactiveSwitchTrack: const Color(0xFFE4E4E7),
          inactiveSwitchThumb: const Color(0xFF71717A),
          inactiveTrack: const Color(0xFFDCDCE2),
          dragHandleColor: Colors.black26,
        ),
    };
  }

  static ThemeData _buildUnified({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceHigh,
    required Color border,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color inactiveSwitchTrack,
    required Color inactiveSwitchThumb,
    required Color inactiveTrack,
    required Color dragHandleColor,
  }) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: surfaceHigh,
      onPrimaryContainer: onSurface,
      secondary: accent,
      onSecondary: Colors.white,
      secondaryContainer: surfaceHigh,
      onSecondaryContainer: onSurface,
      error: accent,
      onError: Colors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surfaceHigh,
      surfaceContainerHigh: Color.lerp(surfaceHigh, isDark ? Colors.white : Colors.black, 0.04)!,
      surfaceContainerHighest: Color.lerp(surfaceHigh, isDark ? Colors.white : Colors.black, 0.08)!,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.6),
    );

    final baseText = isDark ? ThemeData.dark(useMaterial3: true).textTheme : ThemeData.light(useMaterial3: true).textTheme;
    final buttonText = baseText.labelLarge!.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600);
    final segText = baseText.labelLarge!.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
    final chipText = baseText.labelMedium!.copyWith(fontSize: 12, fontWeight: FontWeight.w500, color: onSurface);
    final chipSelectedText = baseText.labelMedium!.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white);
    final titleText = baseText.titleLarge!.copyWith(
      color: onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    );
    final tabText = baseText.titleSmall!.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600);
    final tabUnselectedText = baseText.titleSmall!.copyWith(fontSize: 13.5, fontWeight: FontWeight.w500);
    final snackText = baseText.bodyMedium!.copyWith(color: isDark ? Colors.white : const Color(0xFF18181B), fontSize: 13.5);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border.withValues(alpha: isDark ? 0.75 : 1.0), width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: titleText,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: onSurface,
        unselectedLabelColor: onSurfaceVariant,
        indicatorColor: accent,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: border.withValues(alpha: 0.55),
        labelStyle: tabText,
        unselectedLabelStyle: tabUnselectedText,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return inactiveSwitchThumb;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return inactiveSwitchTrack;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return border;
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return accent;
            return surfaceHigh;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return onSurface;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const BorderSide(color: accent);
            return BorderSide(color: border);
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          textStyle: WidgetStateProperty.all(segText),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: inactiveTrack,
        thumbColor: isDark ? Colors.white : accent,
        overlayColor: accent.withValues(alpha: 0.16),
        trackHeight: 3.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceHigh,
        selectedColor: accent,
        secondarySelectedColor: accent,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: chipText,
        secondaryLabelStyle: chipSelectedText,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      ),
      dividerTheme: DividerThemeData(color: border.withValues(alpha: 0.6), thickness: 0.8, space: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        minVerticalPadding: 10,
        horizontalTitleGap: 14,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: buttonText,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1C1C22) : const Color(0xFFFFFFFF),
        contentTextStyle: snackText,
        actionTextColor: accent,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: dragHandleColor,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
