import 'package:material_ui/material_ui.dart';
import 'package:habitos/core/constants/app_spacing.dart';
import 'package:habitos/core/theme/app_colors.dart';
import 'package:habitos/core/theme/app_typography.dart';
import 'package:habitos/core/theme/habitos_theme_extensions.dart';

/// Builds the light and dark themes from the Stitch design tokens.
///
/// Only components already used by the designs are themed here. Further
/// component themes (inputs, navigation, dialogs) are added together with the
/// first screen that needs them.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, HabitOsColors.light);

  static ThemeData dark() => _build(AppColors.dark, HabitOsColors.dark);

  static ThemeData _build(ColorScheme scheme, HabitOsColors extraColors) {
    final textTheme = AppTypography.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      // Primary action, e.g. "Continue" (48 px tall, radius 12).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      // Secondary action, e.g. "Back" (44 px tall, raised surface, outline).
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          backgroundColor: scheme.surfaceContainerHigh,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      // Quiet action, e.g. "Skip setup".
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          foregroundColor: scheme.onSurfaceVariant,
          textStyle: textTheme.labelLarge,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.base),
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHigh;
        }),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        side: WidgetStateBorderSide.resolveWith((states) {
          return BorderSide(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.outlineVariant,
          );
        }),
      ),
      extensions: [
        extraColors,
        HabitOsTextStyles.withColor(scheme.onSurface),
      ],
    );
  }
}
