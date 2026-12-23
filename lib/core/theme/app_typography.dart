import 'package:material_ui/material_ui.dart';

/// Font families bundled in assets/fonts (registered in pubspec.yaml).
abstract final class AppFonts {
  static const String serif = 'Newsreader';
  static const String sans = 'PlusJakartaSans';
  static const String mono = 'RedHatMono';
}

/// Type scale from the Stitch design tokens.
///
/// Flutter's `height` is a multiple of the font size, so each style is built
/// from the design's pixel line height divided by its font size.
abstract final class AppTypography {
  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    double letterSpacing,
    FontWeight weight,
  ) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
      fontWeight: weight,
    );
  }

  // Design tokens.
  static final TextStyle displayLg =
      _style(AppFonts.serif, 36, 42, -0.5, FontWeight.w500);
  static final TextStyle displayLgMobile =
      _style(AppFonts.serif, 30, 36, -0.4, FontWeight.w500);
  static final TextStyle headlineLg =
      _style(AppFonts.serif, 24, 30, -0.3, FontWeight.w500);
  static final TextStyle headlineMd =
      _style(AppFonts.serif, 20, 26, -0.2, FontWeight.w500);
  static final TextStyle titleMd =
      _style(AppFonts.sans, 16, 22, -0.1, FontWeight.w600);
  static final TextStyle titleSm =
      _style(AppFonts.sans, 14, 20, 0, FontWeight.w600);
  static final TextStyle bodyMd =
      _style(AppFonts.sans, 15, 22, 0, FontWeight.w400);
  static final TextStyle bodySm =
      _style(AppFonts.sans, 13, 19, 0, FontWeight.w400);
  static final TextStyle labelLg =
      _style(AppFonts.sans, 14, 20, 0.1, FontWeight.w500);
  static final TextStyle labelMd =
      _style(AppFonts.sans, 12, 16, 0.2, FontWeight.w500);
  static final TextStyle labelSm =
      _style(AppFonts.sans, 12, 14, 0.3, FontWeight.w500);
  static final TextStyle monoLg =
      _style(AppFonts.mono, 24, 28, -0.5, FontWeight.w500);

  /// The design shows times in mono at headline-md size (step 4 of onboarding).
  static final TextStyle monoMd =
      _style(AppFonts.mono, 20, 26, -0.2, FontWeight.w500);
  static final TextStyle monoSm =
      _style(AppFonts.mono, 12, 16, 0, FontWeight.w500);

  /// Maps the design tokens onto Flutter's 15 Material text roles.
  /// Every role is filled so nothing silently falls back to the default font;
  /// roles with no design token reuse the nearest one.
  static final TextTheme textTheme = TextTheme(
    displayLarge: displayLg,
    displayMedium: displayLgMobile,
    displaySmall: headlineLg,
    headlineLarge: headlineLg,
    headlineMedium: headlineMd,
    headlineSmall: headlineMd,
    titleLarge: titleMd,
    titleMedium: titleMd,
    titleSmall: titleSm,
    bodyLarge: bodyMd,
    bodyMedium: bodyMd,
    bodySmall: bodySm,
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: labelSm,
  );
}
