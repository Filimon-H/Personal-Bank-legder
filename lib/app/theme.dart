import 'package:flutter/material.dart';

/// Design tokens. Every screen takes spacing, radii and colours from here,
/// never ad-hoc values.
///
/// Direction: calm and flat. One accent used sparingly, off-white canvas,
/// white cards separated by hairlines instead of shadows, and colour kept
/// for meaning (income, errors), not decoration.
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0; // screen margin
  static const xl = 24.0; // between sections
  static const xxl = 32.0;
}

abstract final class Radii {
  static const sm = 8.0; // small tiles, bars
  static const md = 12.0; // logo tiles, inputs
  static const lg = 16.0; // cards
  static const sheet = 28.0;
  static const pill = 999.0;
}

/// Colours with a meaning, in both modes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.hairline,
    required this.muted,
    required this.canvas,
  });

  /// Money in. Spending stays in the normal text colour.
  final Color income;
  final Color hairline;
  final Color muted;
  final Color canvas;

  static const light = AppColors(
    income: Color(0xFF1B7F4B),
    hairline: Color(0xFFE5E7EB),
    muted: Color(0xFF6B7280),
    canvas: Color(0xFFF9FAFC),
  );

  static const dark = AppColors(
    income: Color(0xFF5DD39E),
    hairline: Color(0xFF263041),
    muted: Color(0xFF9CA3AF),
    canvas: Color(0xFF0B0F14),
  );

  @override
  AppColors copyWith({
    Color? income,
    Color? hairline,
    Color? muted,
    Color? canvas,
  }) => AppColors(
    income: income ?? this.income,
    hairline: hairline ?? this.hairline,
    muted: muted ?? this.muted,
    canvas: canvas ?? this.canvas,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
    );
  }
}

extension AppThemeX on BuildContext {
  /// The app's colours, or the defaults for the current brightness when a
  /// screen is shown outside the app theme (tests, previews).
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark
            ? AppColors.dark
            : AppColors.light);
  }
}

/// Digits that line up in columns, for every amount.
const tabular = [FontFeature.tabularFigures()];

const _accent = Color(0xFF2B4C7E); // ink blue, kept apart from income green

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? AppColors.dark : AppColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: _accent,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
      ).copyWith(
        primary: dark ? const Color(0xFFA9C3EC) : _accent,
        surface: dark ? const Color(0xFF121821) : Colors.white,
        surfaceContainerLowest: c.canvas,
        surfaceContainerHighest: dark
            ? const Color(0xFF1C2431)
            : const Color(0xFFEFF1F5),
        outlineVariant: c.hairline,
        error: dark ? const Color(0xFFF87171) : const Color(0xFFC62828),
      );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.canvas,
    extensions: [c],
    textTheme: text.copyWith(
      // Hero numbers: big, heavy, tight.
      displaySmall: text.displaySmall?.copyWith(
        fontSize: 38,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        fontFeatures: tabular,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.canvas,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(color: c.hairline),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: scheme.primary.withValues(alpha: 0.12),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? scheme.primary : c.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelSmall?.copyWith(
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? scheme.primary : c.muted,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: BorderSide(color: c.hairline),
      backgroundColor: scheme.surface,
      selectedColor: scheme.primary.withValues(alpha: 0.12),
      showCheckmark: false,
      labelStyle: text.labelLarge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: c.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: c.hairline),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: const StadiumBorder()),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: scheme.primary.withValues(alpha: 0.12),
        side: BorderSide(color: c.hairline),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: Space.lg),
      minVerticalPadding: Space.md,
    ),
  );
}
