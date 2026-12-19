import 'package:flutter/material.dart';

/// Brand constants that don't change between light and dark.
class AppColors {
  static const seed = Color(0xFF00796B);

  /// Splash and launcher icon background.
  static const brand = Color(0xFF00796B);
}

/// Status colors (below / within / above range, notes, neutral).
/// Light and dark sets both meet WCAG AA (4.5:1) on their card color.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.below,
    required this.within,
    required this.above,
    required this.note,
    required this.neutral,
  });

  final Color below;
  final Color within;
  final Color above;
  final Color note;
  final Color neutral;

  static const light = StatusColors(
    below: Color(0xFFB45309), // amber 700
    within: Color(0xFF15803D), // green 700
    above: Color(0xFFB91C1C), // red 700
    note: Color(0xFF6D28D9), // violet 700
    neutral: Color(0xFF5B6766),
  );

  static const dark = StatusColors(
    below: Color(0xFFFBBF24), // amber 400
    within: Color(0xFF4ADE80), // green 400
    above: Color(0xFFF87171), // red 400
    note: Color(0xFFC4B5FD), // violet 300
    neutral: Color(0xFFAAB5B4),
  );

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>()!;

  @override
  StatusColors copyWith({
    Color? below,
    Color? within,
    Color? above,
    Color? note,
    Color? neutral,
  }) => StatusColors(
    below: below ?? this.below,
    within: within ?? this.within,
    above: above ?? this.above,
    note: note ?? this.note,
    neutral: neutral ?? this.neutral,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      below: Color.lerp(below, other.below, t)!,
      within: Color.lerp(within, other.within, t)!,
      above: Color.lerp(above, other.above, t)!,
      note: Color.lerp(note, other.note, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
    );
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    final background = isDark
        ? const Color(0xFF0F1514)
        : const Color(0xFFF4F7F6);
    final card = isDark ? const Color(0xFF1A2221) : Colors.white;
    final inputFill = isDark
        ? const Color(0xFF243030)
        : const Color(0xFFEDF2F1);

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final t = base.textTheme;

    // PRD §6.3: no text smaller than 16 sp.
    final text = t.copyWith(
      displaySmall: t.displaySmall?.copyWith(fontWeight: FontWeight.w700),
      headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: t.titleSmall?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 17),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 16),
      bodySmall: t.bodySmall?.copyWith(fontSize: 16),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: t.labelMedium?.copyWith(fontSize: 16),
    );

    final rounded14 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonSize = Size(64, 52);

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: background,
      extensions: [isDark ? StatusColors.dark : StatusColors.light],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: text.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontSize: 24,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        labelStyle: text.bodyLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded14,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded14,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.5),
        space: 1,
      ),
    );
  }
}
