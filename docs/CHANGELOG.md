# Changelog

## 2026-12-19: Project setup
- Created GitHub repo (Gamerater/habitos), Flutter project, folder structure.
- Merged remote "Initial commit" with local history (--allow-unrelated-histories). Remote README.md was deleted.
- Verified default counter app runs on Android emulator (API 35).
- Application ID confirmed: com.habitOS.habitos.

## 2026-12-19: Database Stage 1 (verified 2026-12-20: build OK, analyze clean, 34 tests pass)
- Created: lib/models/{db_enum,habit_enums}.dart, lib/core/database/{converters,app_database}.dart,
  lib/core/database/tables/{habits,habit_schedules,habit_logs}_table.dart,
  lib/core/utilities/{local_date,weekday_mask}.dart, lib/features/habits/data/habit_repository.dart,
  tests for utilities and repository, docs/DATABASE_SCHEMA.md.
- Dependencies added: drift 2.36.0, drift_flutter 0.3.1, path_provider 2.1.7, uuid 4.7.0;
  dev: drift_dev 2.36.0, build_runner 2.17.2.
- Note: build_runner 2.17 no longer accepts --delete-conflicting-outputs.

## 2026-12-20: Database Stage 2, app_settings and schema v2 (NOT yet verified)
- Created: lib/core/database/tables/app_settings_table.dart, lib/core/constants/setting_keys.dart,
  lib/features/settings/data/settings_repository.dart, test/features/settings/settings_repository_test.dart,
  test/core/database/migration_test.dart, drift_schemas/*.json, test/generated_migrations/* (generated).
- Modified: lib/core/database/app_database.dart (schemaVersion 2, v1->v2 migration, super parameter),
  docs/*.md.
- Dependencies: none added.
- Behaviour: key-value settings table with typed access; first real migration with a migration test.
