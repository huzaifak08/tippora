import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand colours, spacing and ThemeData for Tippora.
abstract final class AppColors {
  static const Color seed = Color(0xFF0FB9A0);
  static const Color coral = Color(0xFFFF7A59);
  static const Color amber = Color(0xFFFFB547);

  static const List<Color> heroLight = [
    Color(0xFF0FB9A0),
    Color(0xFF0A8F86),
    Color(0xFF0B6E73),
  ];
  static const List<Color> heroDark = [
    Color(0xFF0E8C7B),
    Color(0xFF0A5F60),
    Color(0xFF0A3F48),
  ];
}

/// 8pt spacing grid.
abstract final class Gap {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double card = 24;
  static const double tile = 16;
  static const double chip = 14;
}

/// Theme extension for colours that are not part of [ColorScheme].
@immutable
class TipporaColors extends ThemeExtension<TipporaColors> {
  const TipporaColors({
    required this.heroGradient,
    required this.accent,
    required this.onAccent,
    required this.muted,
    required this.cardShadow,
  });

  final List<Color> heroGradient;
  final Color accent;
  final Color onAccent;
  final Color muted;
  final Color cardShadow;

  static TipporaColors of(BuildContext context) =>
      Theme.of(context).extension<TipporaColors>()!;

  @override
  TipporaColors copyWith({
    List<Color>? heroGradient,
    Color? accent,
    Color? onAccent,
    Color? muted,
    Color? cardShadow,
  }) {
    return TipporaColors(
      heroGradient: heroGradient ?? this.heroGradient,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      muted: muted ?? this.muted,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  TipporaColors lerp(TipporaColors? other, double t) {
    if (other == null) return this;
    return TipporaColors(
      heroGradient: List<Color>.generate(
        heroGradient.length,
        (i) => Color.lerp(heroGradient[i], other.heroGradient[i], t)!,
      ),
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      tertiary: isDark ? AppColors.amber : AppColors.coral,
      onTertiary: isDark ? const Color(0xFF3A2400) : Colors.white,
      surface: isDark ? const Color(0xFF0E1514) : const Color(0xFFF6FAF9),
      surfaceContainerLow: isDark
          ? const Color(0xFF151E1D)
          : const Color(0xFFFFFFFF),
      surfaceContainer: isDark
          ? const Color(0xFF1A2423)
          : const Color(0xFFEEF5F3),
      surfaceContainerHigh: isDark
          ? const Color(0xFF222D2C)
          : const Color(0xFFE5EFEC),
    );

    final muted = scheme.onSurface.withValues(alpha: isDark ? 0.62 : 0.58);

    final baseText = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    ).textTheme;
    final textTheme = baseText.copyWith(
      displayMedium: baseText.displayMedium?.copyWith(
        fontSize: 44,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      extensions: [
        TipporaColors(
          heroGradient: isDark ? AppColors.heroDark : AppColors.heroLight,
          accent: scheme.tertiary,
          onAccent: scheme.onTertiary,
          muted: muted,
          cardShadow: isDark
              ? Colors.black.withValues(alpha: 0.45)
              : const Color(0xFF0B6E73).withValues(alpha: 0.14),
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: overlayStyle(brightness),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.5),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.m,
          vertical: Gap.m,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        hintStyle: TextStyle(color: muted),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primary.withValues(alpha: 0.18),
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        valueIndicatorColor: scheme.primary,
        valueIndicatorTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHigh,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.card + 4),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
