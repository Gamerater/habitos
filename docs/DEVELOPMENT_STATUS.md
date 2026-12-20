# Development Status (updated 2026-12-19)

## Current milestone
2. Database and data models, Stage 1 (habits, habit_schedules, habit_logs)

## Completed
- Milestone 1: project setup, toolchain, GitHub, docs (verified by owner).
- Stage 1 code written: enums, converters, three tables, AppDatabase, date helpers, HabitRepository, tests.

## Awaiting verification (code exists but has NOT been run)
- build_runner generation, flutter analyze, flutter test. Results to be reported by the owner.

## Pending
- Stage 2+: app_settings (needed before onboarding), activity_sessions, quit tables, routines, reminders, reflections.
- Onboarding UI (waits for app_settings and the theme task).
- Drift schema dump and migration tests (after v1 generates cleanly).

## Known bugs
None known. See KNOWN_ISSUES.md.

## Testing status
34 unit tests pass (date helpers, weekday masks, database constraints, repository rules).
No UI tests. No migration tests yet (only schema v1 exists).

## Verified (2026-12-20, by owner)
- build_runner generated app_database.g.dart; flutter analyze clean; flutter test: 34 passed.
- Android emulator build with the database dependencies succeeds (owner, 2026-12-20).

## Not yet verified
- AppDatabase.open() on a real device (not called anywhere yet).