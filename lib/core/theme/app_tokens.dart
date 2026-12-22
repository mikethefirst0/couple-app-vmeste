import 'package:material_ui/material_ui.dart';

/// Semantic color tokens of the warm organic palette (BLUEPRINT section 4.1).
///
/// Every token pair used for text meets WCAG AA contrast (>= 4.5:1) in both
/// Light and Dark themes. [AppGradients.contrastRatio] is used by tests and by
/// [AppGradients.contrastScrimFor] to verify that guarantee.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surfaceBase,
    required this.surfaceElevated,
    required this.surfaceTinted,
    required this.accentWarm,
    required this.accentCalm,
    required this.accentGlow,
    required this.sosSurface,
    required this.sosAccent,
    required this.checkinWarm,
    required this.matchGlow,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.onAccentWarm,
    required this.onAccentCalm,
    required this.onAccentGlow,
  });

  final Color surfaceBase;
  final Color surfaceElevated;
  final Color surfaceTinted;
  final Color accentWarm;
  final Color accentCalm;
  final Color accentGlow;
  final Color sosSurface;

  /// Wave 2 tokens (BLUEPRINT_WAVE2 section 9).
  final Color sosAccent;
  final Color checkinWarm;
  final Color matchGlow;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color onAccentWarm;
  final Color onAccentCalm;
  final Color onAccentGlow;

  static const light = AppColors(
    surfaceBase: Color(0xFFFAF6F0),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceTinted: Color(0xFFF2EBE1),
    accentWarm: Color(0xFFC86D51),
    accentCalm: Color(0xFF5B8269),
    accentGlow: Color(0xFFD9A14A),
    sosSurface: Color(0xFFE6EFEA),
    sosAccent: Color(0xFF5E8F7B),
    checkinWarm: Color(0xFFF4D9C6),
    matchGlow: Color(0xFFFFD9A8),
    onSurface: Color(0xFF2B211C),
    onSurfaceVariant: Color(0xFF6B5B52),
    // Dark ink on terracotta gives 4.81:1 (Light) and 6.68:1 (Dark); white
    // would only give 3.64:1 on the Light terracotta token.
    onAccentWarm: Color(0xFF241611),
    onAccentCalm: Color(0xFF000000),
    onAccentGlow: Color(0xFF241611),
  );

  static const dark = AppColors(
    surfaceBase: Color(0xFF181614),
    surfaceElevated: Color(0xFF24201D),
    surfaceTinted: Color(0xFF2E2925),
    accentWarm: Color(0xFFDF8A6E),
    accentCalm: Color(0xFF7EA88E),
    accentGlow: Color(0xFFE4B465),
    sosSurface: Color(0xFF17241E),
    sosAccent: Color(0xFF8DBBA6),
    checkinWarm: Color(0xFF3A2A22),
    matchGlow: Color(0xFF6B4A2A),
    onSurface: Color(0xFFF3ECE4),
    onSurfaceVariant: Color(0xFFC9BBB0),
    onAccentWarm: Color(0xFF241611),
    onAccentCalm: Color(0xFF000000),
    onAccentGlow: Color(0xFF241611),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? light;

  @override
  AppColors copyWith({
    Color? surfaceBase,
    Color? surfaceElevated,
    Color? surfaceTinted,
    Color? accentWarm,
    Color? accentCalm,
    Color? accentGlow,
    Color? sosSurface,
    Color? sosAccent,
    Color? checkinWarm,
    Color? matchGlow,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? onAccentWarm,
    Color? onAccentCalm,
    Color? onAccentGlow,
  }) {
    return AppColors(
      surfaceBase: surfaceBase ?? this.surfaceBase,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceTinted: surfaceTinted ?? this.surfaceTinted,
      accentWarm: accentWarm ?? this.accentWarm,
      accentCalm: accentCalm ?? this.accentCalm,
      accentGlow: accentGlow ?? this.accentGlow,
      sosSurface: sosSurface ?? this.sosSurface,
      sosAccent: sosAccent ?? this.sosAccent,
      checkinWarm: checkinWarm ?? this.checkinWarm,
      matchGlow: matchGlow ?? this.matchGlow,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      onAccentWarm: onAccentWarm ?? this.onAccentWarm,
      onAccentCalm: onAccentCalm ?? this.onAccentCalm,
      onAccentGlow: onAccentGlow ?? this.onAccentGlow,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      surfaceBase: Color.lerp(surfaceBase, other.surfaceBase, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceTinted: Color.lerp(surfaceTinted, other.surfaceTinted, t)!,
      accentWarm: Color.lerp(accentWarm, other.accentWarm, t)!,
      accentCalm: Color.lerp(accentCalm, other.accentCalm, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      sosSurface: Color.lerp(sosSurface, other.sosSurface, t)!,
      sosAccent: Color.lerp(sosAccent, other.sosAccent, t)!,
      checkinWarm: Color.lerp(checkinWarm, other.checkinWarm, t)!,
      matchGlow: Color.lerp(matchGlow, other.matchGlow, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      onAccentWarm: Color.lerp(onAccentWarm, other.onAccentWarm, t)!,
      onAccentCalm: Color.lerp(onAccentCalm, other.onAccentCalm, t)!,
      onAccentGlow: Color.lerp(onAccentGlow, other.onAccentGlow, t)!,
    );
  }
}

/// Gradients, scrims and contrast helpers (BLUEPRINT section 4.2).
abstract final class AppGradients {
  static const Color scrimBase = Color(0xFF141012);
  static const double heroScrimAlpha = 0.28;

  /// Dark scrim required under white text on the hero gradient.
  static const Color heroScrim = Color.fromRGBO(20, 16, 18, heroScrimAlpha);

  /// "Тёплое притяжение" hero gradient.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD66D5B), Color(0xFF9B5DE5)],
  );

  /// "Свет роста" reward gradient.
  static const LinearGradient reward = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B8269), Color(0xFFE4B465)],
  );

  static double contrastRatio(Color first, Color second) {
    final a = first.computeLuminance();
    final b = second.computeLuminance();
    final lighter = a > b ? a : b;
    final darker = a > b ? b : a;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Blends [scrim] over [background] the same way the painter does.
  static Color scrimOver(Color background, Color scrim) =>
      Color.alphaBlend(scrim, background);

  /// Computes the smallest scrim alpha (at least [minimumAlpha]) that keeps
  /// [foreground] at [minContrast] on every color of the gradient.
  ///
  /// This makes [GradientCard] contrast-safe for arbitrary gradients: the
  /// hero gradient uses the blueprint 0.28 alpha, while lighter gradients such
  /// as the reward gradient automatically receive a stronger scrim.
  static Color contrastScrimFor(
    Iterable<Color> colors, {
    Color foreground = Colors.white,
    double minContrast = 4.5,
    double minimumAlpha = heroScrimAlpha,
  }) {
    final stops = colors.toList(growable: false);
    if (stops.isEmpty) {
      return Color.fromRGBO(20, 16, 18, minimumAlpha);
    }

    bool passes(double alpha) {
      final scrim = Color.fromRGBO(20, 16, 18, alpha);
      for (final color in stops) {
        if (contrastRatio(foreground, Color.alphaBlend(scrim, color)) <
            minContrast) {
          return false;
        }
      }
      return true;
    }

    final low = minimumAlpha.clamp(0.0, 1.0);
    if (passes(low)) return Color.fromRGBO(20, 16, 18, low);
    if (!passes(1)) return const Color(0xFF141012);

    var lo = low;
    var hi = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (passes(mid)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return Color.fromRGBO(20, 16, 18, hi);
  }

  /// Smooth terracotta -> honey -> sage interpolation for [BatteryGauge].
  static Color gaugeColor(double level, AppColors colors) {
    final l = level.clamp(0.0, 1.0);
    if (l <= 0.25) return colors.accentWarm;
    if (l < 0.35) {
      return Color.lerp(
        colors.accentWarm,
        colors.accentGlow,
        (l - 0.25) / 0.1,
      )!;
    }
    if (l <= 0.65) return colors.accentGlow;
    if (l < 0.75) {
      return Color.lerp(
        colors.accentGlow,
        colors.accentCalm,
        (l - 0.65) / 0.1,
      )!;
    }
    return colors.accentCalm;
  }
}

/// 8 dp spacing grid from BLUEPRINT section 4.2.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Corner radii from BLUEPRINT section 4.2.
abstract final class AppRadii {
  static const double card = 24;
  static const double sheet = 28;
  static const double button = 16;
  static const double pill = 999;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
}
