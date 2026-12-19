import 'package:flutter/material.dart';

/// Brand constants that don't change between light and dark.
class AppColors {
  /// Calm glass teal: the accent and the seed for the Material 3 scheme.
  static const seed = Color(0xFF0F8B8D);
  static const accentDeep = Color(0xFF0A6466);

  /// Splash and launcher icon background (matches the native splash).
  static const brand = Color(0xFF00796B);

  /// Teal accent gradient used on primary buttons, icon tiles and the ring.
  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [seed, accentDeep],
  );
}

/// The app font, bundled under assets/fonts (SIL Open Font License).
const appFontFamily = 'PlusJakartaSans';

/// Status colors (below / within / above range, notes, neutral).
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
    below: Color(0xFFD97706),
    within: Color(0xFF16A34A),
    above: Color(0xFFDC2626),
    note: Color(0xFF5B5F8A),
    neutral: Color(0xFF5D6B82),
  );

  static const dark = StatusColors(
    below: Color(0xFFFBBF24),
    within: Color(0xFF4ADE80),
    above: Color(0xFFF87171),
    note: Color(0xFFB4B8E6),
    neutral: Color(0xFF9AA8B8),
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

/// Colors for the frosted "calm glass" surfaces.
@immutable
class GlassTokens extends ThemeExtension<GlassTokens> {
  const GlassTokens({
    required this.background,
    required this.cardFill,
    required this.cardBorder,
    required this.cardShadow,
    required this.navFill,
    required this.tileFill,
    required this.glowA,
    required this.glowB,
    required this.glowOpacity,
  });

  /// Page background under the glows.
  final Color background;
  final Color cardFill;
  final Color cardBorder;
  final Color cardShadow;
  final Color navFill;

  /// Small inset tiles inside a card (stats, chips).
  final Color tileFill;
  final Color glowA;
  final Color glowB;
  final double glowOpacity;

  static const light = GlassTokens(
    background: Color(0xFFEDF6F6),
    cardFill: Color(0xB3FFFFFF), // white 70%
    cardBorder: Color(0xF2FFFFFF),
    cardShadow: Color(0x120F2850),
    navFill: Color(0xD1FFFFFF),
    tileFill: Color(0x0A101828),
    glowA: Color(0xFF7FD4D1),
    glowB: Color(0xFFA9D9EE),
    glowOpacity: 0.45,
  );

  static const dark = GlassTokens(
    background: Color(0xFF0C1617),
    cardFill: Color(0x0FFFFFFF), // white 6%
    cardBorder: Color(0x1FFFFFFF),
    cardShadow: Color(0x40000000),
    navFill: Color(0xD9142224),
    tileFill: Color(0x0FFFFFFF),
    glowA: Color(0xFF0F8B8D),
    glowB: Color(0xFF1E5A7A),
    glowOpacity: 0.35,
  );

  static GlassTokens of(BuildContext context) =>
      Theme.of(context).extension<GlassTokens>()!;

  List<BoxShadow> get shadow => [
    BoxShadow(color: cardShadow, blurRadius: 30, offset: const Offset(0, 10)),
  ];

  @override
  GlassTokens copyWith({
    Color? background,
    Color? cardFill,
    Color? cardBorder,
    Color? cardShadow,
    Color? navFill,
    Color? tileFill,
    Color? glowA,
    Color? glowB,
    double? glowOpacity,
  }) => GlassTokens(
    background: background ?? this.background,
    cardFill: cardFill ?? this.cardFill,
    cardBorder: cardBorder ?? this.cardBorder,
    cardShadow: cardShadow ?? this.cardShadow,
    navFill: navFill ?? this.navFill,
    tileFill: tileFill ?? this.tileFill,
    glowA: glowA ?? this.glowA,
    glowB: glowB ?? this.glowB,
    glowOpacity: glowOpacity ?? this.glowOpacity,
  );

  @override
  GlassTokens lerp(GlassTokens? other, double t) {
    if (other == null) return this;
    return GlassTokens(
      background: Color.lerp(background, other.background, t)!,
      cardFill: Color.lerp(cardFill, other.cardFill, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      navFill: Color.lerp(navFill, other.navFill, t)!,
      tileFill: Color.lerp(tileFill, other.tileFill, t)!,
      glowA: Color.lerp(glowA, other.glowA, t)!,
      glowB: Color.lerp(glowB, other.glowB, t)!,
      glowOpacity: glowOpacity + (other.glowOpacity - glowOpacity) * t,
    );
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  /// Space at the bottom of scrolling pages, above the navigation bar.
  static const pageBottomPadding = 24.0;

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final glass = isDark ? GlassTokens.dark : GlassTokens.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? const Color(0xFF4FC3C4) : AppColors.seed,
          onPrimary: isDark ? const Color(0xFF00201F) : Colors.white,
          primaryContainer: isDark
              ? const Color(0xFF0F3B3C)
              : const Color(0xFFE2F3F3),
          onPrimaryContainer: isDark
              ? const Color(0xFFB4ECEB)
              : AppColors.accentDeep,
          surface: glass.background,
          onSurface: isDark ? const Color(0xFFE7EEF0) : const Color(0xFF101828),
          onSurfaceVariant: isDark
              ? const Color(0xFF9AA8B8)
              : const Color(0xFF5D6B82),
          outlineVariant: isDark
              ? const Color(0x24FFFFFF)
              : const Color(0xFFE3E8EF),
        );
    final card = isDark ? const Color(0xFF142224) : Colors.white;
    final inputFill = isDark ? const Color(0x14FFFFFF) : Colors.white;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: appFontFamily,
    );
    final t = base.textTheme;

    final text = t
        .copyWith(
          displayMedium: t.displayMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
          ),
          displaySmall: t.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
          headlineMedium: t.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          headlineSmall: t.headlineSmall?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          titleLarge: t.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: t.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          titleSmall: t.titleSmall?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: t.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: t.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          bodySmall: t.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          labelLarge: t.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          labelMedium: t.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          labelSmall: t.labelSmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final rounded16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    const buttonSize = Size(64, 56);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: glass.background,
      extensions: [isDark ? StatusColors.dark : StatusColors.light, glass],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontSize: 22,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: glass.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(scheme.outlineVariant),
        enabledBorder: inputBorder(scheme.outlineVariant),
        focusedBorder: inputBorder(scheme.primary, 2),
        errorBorder: inputBorder(scheme.error, 1.5),
        focusedErrorBorder: inputBorder(scheme.error, 2),
        labelStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded16,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: rounded16,
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          textStyle: text.labelLarge,
          foregroundColor: isDark ? scheme.primary : AppColors.accentDeep,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          side: WidgetStatePropertyAll(BorderSide(color: glass.cardBorder)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? scheme.primary
                : glass.cardFill,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
          ),
          visualDensity: VisualDensity.standard,
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: glass.tileFill,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: glass.navFill,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primary,
        indicatorShape: const StadiumBorder(),
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? const Color(0xF2142224)
            : const Color(0xF0F7FBFB),
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outline.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dividerTheme: DividerThemeData(
        color: isDark ? const Color(0x14FFFFFF) : const Color(0x12101828),
        space: 1,
      ),
    );
  }
}
