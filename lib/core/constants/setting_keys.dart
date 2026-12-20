/// Keys used in the app_settings table.
///
/// Encodings (see docs/DATABASE_SCHEMA.md):
/// - booleans: 'true' / 'false'
/// - lists: JSON array of strings
/// - times: 'HH:MM' (local)
/// - dates: 'YYYY-MM-DD'
abstract final class SettingKeys {
  /// 'true' once onboarding has finished or been skipped.
  static const String onboardingCompleted = 'onboarding_completed';

  /// Optional name used in greetings.
  static const String displayName = 'display_name';

  /// Optional date of birth. Age is always derived, never stored.
  static const String dateOfBirth = 'date_of_birth';

  /// Local wake-up time, 'HH:MM'. Default 07:00 when unset.
  static const String morningStart = 'morning_start';

  /// Local wind-down time, 'HH:MM'. Default 21:00 when unset.
  static const String eveningWindDown = 'evening_wind_down';

  /// Whether the user wants local reminders. Default false when unset.
  static const String remindersEnabled = 'reminders_enabled';

  /// JSON list of the focus areas chosen in onboarding.
  static const String focusAreas = 'focus_areas';

  /// 'light', 'dark' or 'system'.
  static const String theme = 'theme';

  static const List<String> all = [
    onboardingCompleted,
    displayName,
    dateOfBirth,
    morningStart,
    eveningWindDown,
    remindersEnabled,
    focusAreas,
    theme,
  ];
}
