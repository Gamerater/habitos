# HabitOS: Project Context (updated 2026-12-19)

## Overview
Offline-first habit-building and habit-quitting app. Local analytics and transparent rule-based coaching.
No backend, accounts, cloud, ads or paid APIs. Android first; iOS compatibility considered (no Mac, so iOS is untested).

## Constraints
- No budget, no paid services, no backend, no login.
- All data stays on-device; core features work fully offline.

## Stack
Installed: Flutter, Dart, drift, drift_flutter, path_provider, uuid; dev: drift_dev, build_runner.
Planned: Riverpod, fl_chart, flutter_local_notifications, intl.
Settings storage: `app_settings` table is PROPOSED instead of SharedPreferences (TD-008, awaiting owner approval).
Dependencies are added in the task that first uses them.

## Environment (verified 2026-12-19)
- Flutter 3.50.3 (stable), Dart 3.14.3, Android SDK 36.1.0, JDK 25 (Android Studio bundled)
- Test device: Android emulator, Android 15 (API 35), id emulator-5554
- OS: Windows 11; local path D:\Projects\habitOS\habitos
- Remote: https://github.com/Gamerater/habitos (branch main)
- Application ID: com.habitOS.habitos (owner's choice; keep casing identical everywhere)

## Structure (what exists)
lib/models/ (db_enum.dart, habit_enums.dart)
lib/core/database/ (app_database.dart, converters.dart, tables/*)
lib/core/utilities/ (local_date.dart, weekday_mask.dart)
lib/features/habits/data/habit_repository.dart
test/core/database, test/core/utilities
Other folders from the original skeleton are still empty.

## Database
See docs/DATABASE_SCHEMA.md (implemented) and docs/DATABASE_SPEC.md (intended design).

## Design
Source of truth: Google Stitch designs in docs/design/. Onboarding: 4 steps (welcome + optional name and date of
birth, focus areas, starter habits, daily rhythm). Name and date of birth are optional, stored locally, used for
greetings and a birthday message; age is derived, never stored. Existing design refinements must be preserved.

## Known limitations
- iOS cannot be built or tested (no Mac).
- Database code written but not yet run by the owner (see DEVELOPMENT_STATUS.md).
