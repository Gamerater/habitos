import 'package:material_ui/material_ui.dart';

/// Colour schemes taken from the Stitch design tokens (docs/design/onboarding).
///
/// Roles that Flutter's ColorScheme has no slot for (accent, success, warning,
/// negative and their containers) live in `HabitOsColors`.
abstract final class AppColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF226B46),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD9EDE1),
    onPrimaryContainer: Color(0xFF0B3B22),
    secondary: Color(0xFF4A5D52),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE7E5DE),
    onSecondaryContainer: Color(0xFF1F2E25),
    error: Color(0xFFB83B44),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFCE8E9),
    onErrorContainer: Color(0xFF6E161D),
    surface: Color(0xFFF7F4EE),
    onSurface: Color(0xFF1C1B18),
    surfaceContainerLowest: Color(0xFFFFFDF9),
    surfaceContainerLow: Color(0xFFEFEBE2),
    surfaceContainer: Color(0xFFFFFDF9),
    surfaceContainerHigh: Color(0xFFE7E2D8),
    surfaceContainerHighest: Color(0xFFE7E2D8),
    onSurfaceVariant: Color(0xFF666158),
    outline: Color(0xFF8C857A),
    outlineVariant: Color(0xFFDDD7CB),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF6BC090),
    onPrimary: Color(0xFF082917),
    primaryContainer: Color(0xFF1D3A2A),
    onPrimaryContainer: Color(0xFFB2E8C9),
    secondary: Color(0xFFA0B3A8),
    onSecondary: Color(0xFF17241D),
    secondaryContainer: Color(0xFF2D2A25),
    onSecondaryContainer: Color(0xFFE4E0D8),
    error: Color(0xFFE07A82),
    onError: Color(0xFF3B0B10),
    errorContainer: Color(0xFF3A2023),
    onErrorContainer: Color(0xFFF7B8BD),
    surface: Color(0xFF161513),
    onSurface: Color(0xFFF4F1EA),
    surfaceContainerLowest: Color(0xFF11100E),
    surfaceContainerLow: Color(0xFF1D1B18),
    surfaceContainer: Color(0xFF24221E),
    surfaceContainerHigh: Color(0xFF2D2A25),
    surfaceContainerHighest: Color(0xFF2D2A25),
    onSurfaceVariant: Color(0xFFA6A095),
    outline: Color(0xFF706B62),
    outlineVariant: Color(0xFF3A3630),
  );
}
