# Next Steps

1. Owner: run the Stage 1 steps, report build_runner / analyze / test output.
2. Fix anything that fails; then run `dart run drift_dev schema dump` to save the v1 schema for migration tests.
3. Decide TD-008 (app_settings vs SharedPreferences).
4. Stage 2: app_settings table (needed for onboarding data: name, date of birth, times, onboarding flag).
5. Theme and design tokens from docs/design/onboarding, bundled fonts.
6. Onboarding UI with real habit creation from starter picks.
7. Then activity_sessions (timer) and quit tables.
