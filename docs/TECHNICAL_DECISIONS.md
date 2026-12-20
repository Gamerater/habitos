# Technical Decisions

## TD-001: Add dependencies per task
- Problem: adding the full stack upfront bloats pubspec with unused packages.
- Decision: add each package in the task that first uses it.
- Trade-off: slightly more pubspec edits, cleaner dependency tree.

## TD-002: Develop and test on Android only
- Problem: no Mac, so iOS cannot be built.
- Decision: keep ios/ for future compatibility; test on Android.
- Trade-off: iOS-specific issues stay undiscovered for now.

## TD-003: Keep application ID com.habitOS.habitos
- Problem: mixed-case IDs are unconventional; the ID is permanent after release.
- Decision: keep it (owner's choice). Casing must be identical everywhere.

## TD-004: UUID text keys and UTC millisecond timestamps (from owner's DATABASE_SPEC.md)
- Why: safe import/restore without id collisions; timers need millisecond precision.
- How: `uuid` package; `UtcMillisConverter` because Drift's DateTime column keeps whole seconds.
- Trade-off: one extra dependency and a converter.

## TD-005: snake_case enum values with hand-written CHECK constraints
- Problem: Drift's textEnum stores camelCase names; the spec and exports use snake_case.
- Decision: `DbEnum.dbValue` plus `DbEnumConverter`; CHECK lists written as literal SQL in each table file
  (drift_dev cannot evaluate helper calls there). A test inserts every enum value so the lists cannot drift.
- Trade-off: enum values appear in two places.

## TD-006: Versioned schedules maintained by the repository
- Problem: editing a schedule must not rewrite how past days are judged.
- Decision: one row per schedule period; changing closes the previous period the day before, in one transaction.
- Trade-off: reads need "schedule in force on date X"; overlap rules live in code, not constraints.

## TD-007: Completion is derived; manual habits have one log per day
- Decision: multiple logs per day are allowed for non-manual tracking; manual habits are limited to one log per
  day by the repository (transaction). Whether a day is complete is computed later by the habit engine.
- Trade-off: the rule is enforced in code, not by a database constraint.

## TD-008 (PROPOSED, not approved): store settings in app_settings, not SharedPreferences
- Why: one store to back up and restore; the spec already defines the table.
- Needs: owner approval (changes the stack). Must exist before onboarding.

## TD-009: Timer targets use the *_target columns in seconds
- Removed target_duration_seconds and minimum_duration_seconds from habits (duplicated the target columns).

## TD-010: Day boundary goes through one helper
- `localDateFor(instant, dayStartOffset)`. Default midnight; a "day starts at" setting can be added later in one place.
