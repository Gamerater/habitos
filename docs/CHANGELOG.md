# Changelog

## 2026-12-19: Project setup
- Created GitHub repo (Gamerater/habitos), Flutter project, folder structure.
- Merged remote "Initial commit" with local history (--allow-unrelated-histories). Remote README.md was deleted.
- Verified default counter app runs on Android emulator (API 35).
- Application ID confirmed: com.habitOS.habitos.
- Dependencies added: none (Flutter defaults only).

## 2026-12-19: Database Stage 1 (unverified until owner runs it)
- Created: lib/models/db_enum.dart, lib/models/habit_enums.dart,
  lib/core/database/{converters,app_database}.dart, lib/core/database/tables/{habits,habit_schedules,habit_logs}_table.dart,
  lib/core/utilities/{local_date,weekday_mask}.dart, lib/features/habits/data/habit_repository.dart,
  test/core/utilities/local_date_test.dart, test/core/database/habit_repository_test.dart, docs/DATABASE_SCHEMA.md.
- Modified: docs/*.md, pubspec.yaml (via flutter pub add).
- Generated (by build_runner): lib/core/database/app_database.g.dart.
- Dependencies added: drift, drift_flutter, path_provider, uuid; dev: drift_dev, build_runner.
- Behaviour: local SQLite database with habits, versioned schedules and logs; repository enforces schedule and
  one-manual-log-per-day rules.
- Verified 2026-12-20: build_runner OK, analyze clean, 34 tests pass.
- Resolved versions: drift 2.36.0, drift_flutter 0.3.1, drift_dev 2.36.0, build_runner 2.17.2, uuid 4.7.0, path_provider 2.1.7.
- Saved schema v1 to drift_schemas/. build_runner no longer accepts --delete-conflicting-outputs.
