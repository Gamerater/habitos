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
- Decision: `DbEnum.dbValue` plus `DbEnumConverter`; CHECK lists written as literal SQL in each table file.
  A test inserts every enum value so the lists cannot drift.
- Trade-off: enum values appear in two places.

## TD-006: Versioned schedules maintained by the repository
- Problem: editing a schedule must not rewrite how past days are judged.
- Decision: one row per schedule period; changing closes the previous period the day before, in one transaction.
- Trade-off: reads need "schedule in force on date X"; overlap rules live in code, not constraints.

## TD-007: Completion is derived; manual habits have one log per day
- Decision: multiple logs per day allowed for non-manual tracking; manual habits limited to one per day by the
  repository (transaction). Whether a day is complete is computed later by the habit engine.
- Trade-off: the rule is enforced in code, not by a database constraint.

## TD-008: Settings live in the app_settings table, not SharedPreferences (APPROVED 2026-12-20)
- Problem: preferences could live in SharedPreferences or in the database.
- Decision: app_settings table (from the spec). One store to back up, restore and delete.
- Trade-off: the database must open before the app knows whether to show onboarding (a short loading state).

## TD-009: Timer targets use the *_target columns in seconds
- Removed target_duration_seconds and minimum_duration_seconds from habits (duplicated the target columns).

## TD-010: Day boundary goes through one helper
- `localDateFor(instant, dayStartOffset)`. Default midnight; a "day starts at" setting can be added later in one place.

## TD-011: Migration approach
- Decision: every schema version is dumped to drift_schemas/ and committed; migration tests are generated into
  test/generated_migrations/ and committed. v1->v2 is hand-written because it only adds a table.
  The first migration that changes an existing table must use drift_dev's generated stepByStep() so old steps keep
  using the old table shapes.
- Trade-off: a few generated files in the repo and an extra command per schema change.

## TD-012: SettingsRepository is generic; validation lives with each feature
- Decision: the repository stores text, bool and string lists. Rules such as name length or "date of birth is not
  in the future" are enforced by the onboarding/profile feature, not by the storage layer.

## TD-013: Use material_ui instead of package:flutter/material.dart
- Context: this Flutter version ships Material as the separate official package `material_ui` (already in the
  project template). `package:material_ui/material_ui.dart` replaces `package:flutter/material.dart`.
- Decision: use material_ui everywhere. Third-party widgets that still import the old library may need
  `MaterialUiCompatibilityBridge`.

## TD-014: Bundle static fonts instead of google_fonts
- Problem: the design uses Newsreader, Plus Jakarta Sans, Red Hat Mono; google_fonts downloads at runtime (breaks offline-first).
- Decision: bundle static TTF instances (made from Google's variable fonts, SIL OFL) in assets/fonts. Newsreader is a
  single instance at optical size 24, weight 500 (the design uses weight 500 only). Plus Jakarta Sans 400/500/600,
  Red Hat Mono 500. About 350 KB total.
- Trade-off: no optical-size adjustment between 30 px and 20 px headings; a new weight needs a new file.

## TD-015: Theme scope
- Decision: theme only components the designs already use (buttons, card, divider, checkbox). The input decoration
  theme and others are added with the first screen that needs them (text fields arrive with onboarding step 1).
  Custom roles live in ThemeExtensions (HabitOsColors, HabitOsTextStyles). Default ThemeMode follows the system.
