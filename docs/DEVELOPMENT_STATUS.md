# Development Status (updated 2026-12-20)

## Current milestone
3. Design system and reusable components. Stage 3a (fonts and theme) written.

## Verified (by owner)
- Stage 1 (habits, schedules, logs): build, analyze, tests (2026-12-20).
- Stage 2 (app_settings, schema v2, SettingsRepository, migration test): 47 tests pass in total (2026-12-20).
- Android emulator build with the database dependencies succeeds (2026-12-20).

## Awaiting verification (written, not yet run)
- Stage 3a: bundled fonts, light/dark theme, preview screen, theme tests, new pubspec.yaml.
- Visual check of the preview screen on the emulator in light and dark mode.

## Pending
- Stage 3b: Riverpod, open AppDatabase at start-up, onboarding gate, shared widgets (pill, option card, step dots).
- Onboarding UI wired to real data; icons (shield_lock may not exist in built-in Icons).
- activity_sessions, quit tables, routines, reminders, reflections.
- Verify AppDatabase.open() on the emulator.

## Known bugs
None known. See KNOWN_ISSUES.md.

## Testing status
47 tests pass (database, repositories, date helpers, migration). Stage 3a tests written, not yet run. No UI tests besides
the theme smoke test.
