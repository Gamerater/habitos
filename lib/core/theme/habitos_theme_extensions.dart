import 'package:material_ui/material_ui.dart';
import 'package:habitos/core/theme/app_typography.dart';

/// Colours the Material ColorScheme has no slot for.
/// Read with `Theme.of(context).extension<HabitOsColors>()!` or
/// `context.habitColors`.
@immutable
class HabitOsColors extends ThemeExtension<HabitOsColors> {
  const HabitOsColors({
    required this.accent,
    required this.success,
    required this.warning,
    required this.negative,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color accent;
  final Color success;
  final Color warning;
  final Color negative;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warningContainer;
  final Color onWarningContainer;

  static const HabitOsColors light = HabitOsColors(
    accent: Color(0xFF52A87A),
    success: Color(0xFF4BA173),
    warning: Color(0xFFD9A45B),
    negative: Color(0xFFD87B82),
    successContainer: Color(0xFFE3F2E9),
    onSuccessContainer: Color(0xFF144D2E),
    warningContainer: Color(0xFFFBF3E4),
    onWarningContainer: Color(0xFF6B4B16),
  );

  static const HabitOsColors dark = HabitOsColors(
    accent: Color(0xFF52A87A),
    success: Color(0xFF4BA173),
    warning: Color(0xFFD9A45B),
    negative: Color(0xFFD87B82),
    successContainer: Color(0xFF1B3325),
    onSuccessContainer: Color(0xFF9EE0B9),
    warningContainer: Color(0xFF362C1B),
    onWarningContainer: Color(0xFFF0CD90),
  );

  @override
  HabitOsColors copyWith({
    Color? accent,
    Color? success,
    Color? warning,
    Color? negative,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return HabitOsColors(
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      negative: negative ?? this.negative,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  HabitOsColors lerp(ThemeExtension<HabitOsColors>? other, double t) {
    if (other is! HabitOsColors) return this;
    return HabitOsColors(
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

/// Monospace styles (timers, times, counters), coloured for the active theme.
@immutable
class HabitOsTextStyles extends ThemeExtension<HabitOsTextStyles> {
  const HabitOsTextStyles({
    required this.monoLarge,
    required this.monoMedium,
    required this.monoSmall,
  });

  factory HabitOsTextStyles.withColor(Color color) {
    return HabitOsTextStyles(
      monoLarge: AppTypography.monoLg.copyWith(color: color),
      monoMedium: AppTypography.monoMd.copyWith(color: color),
      monoSmall: AppTypography.monoSm.copyWith(color: color),
    );
  }

  final TextStyle monoLarge;
  final TextStyle monoMedium;
  final TextStyle monoSmall;

  @override
  HabitOsTextStyles copyWith({
    TextStyle? monoLarge,
    TextStyle? monoMedium,
    TextStyle? monoSmall,
  }) {
    return HabitOsTextStyles(
      monoLarge: monoLarge ?? this.monoLarge,
      monoMedium: monoMedium ?? this.monoMedium,
      monoSmall: monoSmall ?? this.monoSmall,
    );
  }

  @override
  HabitOsTextStyles lerp(ThemeExtension<HabitOsTextStyles>? other, double t) {
    if (other is! HabitOsTextStyles) return this;
    return HabitOsTextStyles(
      monoLarge: TextStyle.lerp(monoLarge, other.monoLarge, t)!,
      monoMedium: TextStyle.lerp(monoMedium, other.monoMedium, t)!,
      monoSmall: TextStyle.lerp(monoSmall, other.monoSmall, t)!,
    );
  }
}

extension HabitOsThemeContext on BuildContext {
  HabitOsColors get habitColors => Theme.of(this).extension<HabitOsColors>()!;
  HabitOsTextStyles get monoStyles =>
      Theme.of(this).extension<HabitOsTextStyles>()!;
}
