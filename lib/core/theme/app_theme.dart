import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Material 3 Expressive themes built from the warm organic palette.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors tokens, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: tokens.accentWarm,
          brightness: brightness,
        ).copyWith(
          primary: tokens.accentWarm,
          onPrimary: tokens.onAccentWarm,
          secondary: tokens.accentCalm,
          onSecondary: tokens.onAccentCalm,
          tertiary: tokens.accentGlow,
          onTertiary: tokens.onAccentGlow,
          surface: tokens.surfaceBase,
          onSurface: tokens.onSurface,
          onSurfaceVariant: tokens.onSurfaceVariant,
          surfaceContainerLowest: tokens.surfaceBase,
          surfaceContainerLow: tokens.surfaceBase,
          surfaceContainer: tokens.surfaceElevated,
          surfaceContainerHigh: tokens.surfaceElevated,
          surfaceContainerHighest: tokens.surfaceTinted,
          outline: tokens.onSurfaceVariant,
          outlineVariant: tokens.surfaceTinted,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.surfaceBase,
      canvasColor: tokens.surfaceBase,
      extensions: [tokens],
    );

    final buttonTextStyle = base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: tokens.onSurface,
        displayColor: tokens.onSurface,
      ),
      cardTheme: CardThemeData(
        color: tokens.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(
            color: tokens.onSurfaceVariant.withValues(alpha: 0.14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(
          color: tokens.onSurfaceVariant.withValues(alpha: 0.35),
        ),
        backgroundColor: tokens.surfaceBase,
        selectedColor: tokens.surfaceTinted,
        checkmarkColor: tokens.onSurface,
        labelStyle: base.textTheme.labelLarge?.copyWith(
          color: tokens.onSurface,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.surfaceTinted,
        indicatorShape: const StadiumBorder(),
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => base.textTheme.labelMedium?.copyWith(
            color: tokens.onSurface,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.all(
          IconThemeData(color: tokens.onSurface),
        ),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: tokens.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: tokens.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accentWarm,
          foregroundColor: tokens.onAccentWarm,
          disabledBackgroundColor: tokens.surfaceTinted,
          disabledForegroundColor: tokens.onSurfaceVariant,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.pillBorder,
          ),
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.onSurface,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: BorderSide(color: tokens.onSurfaceVariant),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
          textStyle: buttonTextStyle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.onSurface,
          minimumSize: const Size(64, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
          textStyle: buttonTextStyle,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surfaceElevated,
        modalBackgroundColor: tokens.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.surfaceTinted, thickness: 1),
      inputDecorationTheme: InputDecorationThemeData(
        // Keep focused labels/helpers on ink tokens instead of raw terracotta
        // so every input state meets 4.5:1 in both themes.
        labelStyle: base.textTheme.bodyLarge?.copyWith(
          color: tokens.onSurfaceVariant,
        ),
        floatingLabelStyle: base.textTheme.bodyLarge?.copyWith(
          color: tokens.onSurface,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: base.textTheme.bodySmall?.copyWith(
          color: tokens.onSurfaceVariant,
        ),
        hintStyle: base.textTheme.bodyLarge?.copyWith(
          color: tokens.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.onSurface,
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(
          color: tokens.surfaceBase,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [tokens],
    );
  }
}
