# HabitOS — Complete Database Schema Specification

## 1. Database Architecture

- Database: SQLite
- Flutter integration: Drift ORM
- Storage: 100% local on device
- Primary keys: UUID (TEXT)
- Timestamps: UTC Unix milliseconds (INTEGER)
- Calendar dates: ISO 8601 date strings (`YYYY-MM-DD`)
- Foreign keys: Enabled
- Migrations: Required for every schema change
- No backend, cloud database, authentication or external database services.

Use appropriate SQLite types:
- TEXT
- INTEGER
- REAL
- BLOB (only when necessary)

All tables must have appropriate primary keys, foreign keys, indexes, constraints and default values.

---

# 2. CORE TABLES

## A. habits

Stores all habits, including habits users want to build and habits they want to quit.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| name | TEXT | NOT NULL |
| description | TEXT | Optional |
| icon | TEXT | Icon identifier |
| color | TEXT | Colour identifier or hex |
| habit_type | TEXT | build / quit |
| tracking_type | TEXT | manual / quantity / countdown / stopwatch / checklist |
| unit | TEXT | Optional measurement unit |
| minimum_target | REAL | Optional |
| standard_target | REAL | Optional |
| extended_target | REAL | Optional |
| target_duration_seconds | INTEGER | Optional |
| minimum_duration_seconds | INTEGER | Optional |
| completion_rule | TEXT | standard_target / minimum_target / manual_confirmation |
| start_date | TEXT | ISO date |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |
| archived_at | INTEGER | Nullable |

## B. habit_schedules

Stores habit frequency and scheduling information.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| frequency_type | TEXT | daily / selected_weekdays / weekly_target / interval |
| weekdays_mask | INTEGER | Bitmask for selected weekdays |
| target_per_week | INTEGER | Optional |
| interval_days | INTEGER | Optional |
| start_date | TEXT | ISO date |
| end_date | TEXT | Nullable |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Support multiple schedules over time if users change their habit frequency.

## C. habit_logs

Stores actual habit activity and completion records.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| local_date | TEXT | ISO date |
| status | TEXT | completed / partial / skipped |
| actual_value | REAL | Actual measured value |
| target_value | REAL | Target snapshot at logging time |
| unit | TEXT | Measurement unit snapshot |
| notes | TEXT | Optional |
| source | TEXT | manual / timer / checklist |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Allow multiple logs per habit per day when appropriate.

Do not create artificial missed-day records. Calculate missed days from schedules and actual logs.

## D. activity_sessions

Stores countdown and stopwatch sessions.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| log_id | TEXT | FK → habit_logs.id, nullable |
| session_type | TEXT | countdown / stopwatch |
| status | TEXT | active / paused / completed / abandoned |
| started_at | INTEGER | UTC timestamp |
| ended_at | INTEGER | Nullable |
| paused_at | INTEGER | Nullable |
| total_paused_seconds | INTEGER | Default 0 |
| target_duration_seconds | INTEGER | Nullable |
| actual_duration_seconds | INTEGER | Nullable |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Persist session state so timers survive app closure and device restarts.

Calculate elapsed time using timestamps rather than depending exclusively on periodic background timers.

---

# 3. HABIT-QUITTING TABLES

## E. quit_attempts

Each record represents one attempt to quit a particular habit.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| started_at | INTEGER | NOT NULL |
| ended_at | INTEGER | Nullable |
| end_reason | TEXT | setback / completed / stopped_tracking |
| reason | TEXT | Optional reflection |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Preserve historical attempts. Never overwrite previous attempts when a setback occurs.

## F. quit_events

Stores urges, lapses, reflections and other relevant events.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| attempt_id | TEXT | FK → quit_attempts.id |
| event_type | TEXT | urge / lapse / relapse / reflection / replacement_action |
| occurred_at | INTEGER | NOT NULL |
| trigger | TEXT | Optional |
| emotion | TEXT | Optional |
| context | TEXT | Optional |
| replacement_action | TEXT | Optional |
| notes | TEXT | Optional |
| created_at | INTEGER | NOT NULL |

Support trigger analysis and behavioural insights using this data.

Do not use shaming language or automatically treat every urge as a setback.

---

# 4. ROUTINE TABLES

## G. routines

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| name | TEXT | NOT NULL |
| description | TEXT | Optional |
| icon | TEXT | Optional |
| color | TEXT | Optional |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |
| archived_at | INTEGER | Nullable |

## H. routine_habits

Connects habits with routines and determines their order.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| routine_id | TEXT | FK → routines.id |
| habit_id | TEXT | FK → habits.id |
| position | INTEGER | NOT NULL |
| is_required | INTEGER | Default 1 |
| created_at | INTEGER | NOT NULL |

The same habit may belong to multiple routines.

## I. routine_logs

Tracks individual routine executions.

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| routine_id | TEXT | FK → routines.id |
| started_at | INTEGER | NOT NULL |
| ended_at | INTEGER | Nullable |
| status | TEXT | in_progress / completed / abandoned |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

---

# 5. SUPPORTING TABLES

## J. reminders

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| time | TEXT | Local time, HH:MM |
| weekdays_mask | INTEGER | Selected weekdays |
| is_enabled | INTEGER | Default 1 |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Support multiple reminders per habit.

## K. daily_reflections

| Field | Type | Constraints / Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| local_date | TEXT | ISO date |
| mood | INTEGER | Optional rating |
| energy | INTEGER | Optional rating |
| notes | TEXT | Optional |
| created_at | INTEGER | NOT NULL |
| updated_at | INTEGER | NOT NULL |

Consider a unique constraint on local_date if only one daily reflection is allowed per day.

## L. app_settings

Stores user preferences and application configuration.

| Field | Type | Constraints / Purpose |
|---|---|---|
| key | TEXT | PK |
| value | TEXT | Setting value |
| updated_at | INTEGER | NOT NULL |

Examples:
- theme
- onboarding_completed
- week_start_day
- preferred_time_format
- default_reminder_behavior
- privacy_preferences
- backup_preferences

---

# 6. FUTURE FEATURE TABLES

These tables are part of the planned HabitOS architecture. Document their intended structure, but do not implement them until the relevant feature is approved.

## M. habit_experiments

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| name | TEXT | Experiment name |
| hypothesis | TEXT | Optional |
| variable_type | TEXT | schedule / target / duration |
| start_date | TEXT | ISO date |
| end_date | TEXT | Nullable |
| status | TEXT | planned / active / completed / abandoned |
| created_at | INTEGER | Timestamp |
| updated_at | INTEGER | Timestamp |

## N. experiment_results

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| experiment_id | TEXT | FK → habit_experiments.id |
| observation_date | TEXT | ISO date |
| metric_name | TEXT | Metric identifier |
| metric_value | REAL | Measured value |
| notes | TEXT | Optional |
| created_at | INTEGER | Timestamp |

## O. points_ledger

Tracks points earned and spent.

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| transaction_type | TEXT | earned / spent / adjustment |
| source_type | TEXT | habit / routine / milestone / experiment / reward |
| source_id | TEXT | Associated record ID |
| points | INTEGER | Positive or negative amount |
| idempotency_key | TEXT | UNIQUE |
| description | TEXT | Transaction description |
| created_at | INTEGER | Timestamp |

Keep lifetime XP, available spendable points and spent points conceptually separate.

Do not implement this table until the points feature is approved.

## P. achievements

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| name | TEXT | Achievement name |
| description | TEXT | Description |
| icon | TEXT | Icon identifier |
| achievement_type | TEXT | Achievement category |
| requirement_config | TEXT | JSON configuration |
| is_active | INTEGER | Default 1 |
| created_at | INTEGER | Timestamp |

## Q. user_achievements

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| achievement_id | TEXT | FK → achievements.id |
| unlocked_at | INTEGER | Timestamp |
| progress_value | REAL | Optional progress |
| is_unlocked | INTEGER | Default 0 |

## R. habit_tags

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| name | TEXT | Tag name |
| color | TEXT | Optional |
| created_at | INTEGER | Timestamp |

## S. habit_tag_links

| Field | Type | Purpose |
|---|---|---|
| id | TEXT | PK, UUID |
| habit_id | TEXT | FK → habits.id |
| tag_id | TEXT | FK → habit_tags.id |

Add a unique constraint on (habit_id, tag_id).

---

# 7. DATABASE RELATIONSHIPS

- habits → habit_schedules: One-to-many
- habits → habit_logs: One-to-many
- habits → activity_sessions: One-to-many
- habit_logs → activity_sessions: One-to-many or optional association, depending on session grouping
- habits → quit_attempts: One-to-many
- quit_attempts → quit_events: One-to-many
- routines → routine_habits: One-to-many
- habits → routine_habits: One-to-many
- routines → routine_logs: One-to-many
- habits → reminders: One-to-many
- habits → habit_experiments: One-to-many
- habit_experiments → experiment_results: One-to-many
- achievements → user_achievements: One-to-many
- habits → habit_tag_links: One-to-many
- habit_tags → habit_tag_links: One-to-many

---

# 8. DATABASE INDEXES AND CONSTRAINTS

Create appropriate indexes for:

- habit_logs(habit_id, local_date)
- activity_sessions(habit_id, started_at)
- quit_attempts(habit_id, started_at)
- quit_events(attempt_id, occurred_at)
- habit_schedules(habit_id)
- routine_habits(routine_id, position)
- routine_logs(routine_id, started_at)
- reminders(habit_id, is_enabled)
- habit_experiments(habit_id, start_date)

Additional requirements:

1. Enable SQLite foreign-key enforcement.
2. Use UUID primary keys.
3. Add NOT NULL constraints where required.
4. Add CHECK constraints for valid statuses, non-negative durations and valid target values.
5. Prevent duplicate active quit attempts for the same habit.
6. Prevent duplicate routine-habit associations.
7. Use transactions for related writes.
8. Use appropriate ON DELETE behaviour.
9. Archive records where historical data must be preserved.
10. Add database migrations and test them.

---

# 9. IMPORTANT BUSINESS LOGIC

The database must store source data, not redundant calculated values.

Calculate dynamically:

- Current streaks
- Longest streaks
- Completion percentages
- Weekly and monthly consistency
- Heatmap intensity
- Best weekdays
- Best completion times
- Missed-habit patterns
- Quit-habit elapsed time
- Milestone progress
- Recovery patterns

Do not create separate database tables for heatmap cells, streak counters or calculated completion percentages.

The heatmap must be generated from habit_logs and the applicable habit schedule.

For quit habits:
- Preserve all historical attempts.
- A setback must not erase historical progress.
- Calculate elapsed time from timestamps.
- Keep cumulative historical statistics separate from the current attempt.
- Use habit-appropriate terminology instead of assuming every habit is measured in clean days.

---

# 10. DATA AND TIME HANDLING

1. Store event timestamps in UTC Unix milliseconds.
2. Store local calendar dates separately as ISO 8601 date strings.
3. Store reminder times as local HH:MM values.
4. Handle daylight-saving and timezone changes.
5. Prevent duplicate daily logs where the tracking model requires one per day.
6. Support multiple sessions for habits that can be completed in parts.
7. Never assume that a date change always means 24 elapsed hours.
8. Test date boundaries, midnight, timezone changes and device restarts.

---

# 11. BACKUP AND DATA PRIVACY

HabitOS is fully offline.

Requirements:
- All personal information stays on-device.
- No analytics or personal data transmitted externally.
- Support local JSON export/import.
- Validate imported data before replacing existing records.
- Preserve relationships during restoration.
- Use database transactions for imports.
- Version backup files for future compatibility.
- Provide an explicit user-controlled data deletion option.

---

# 12. IMPLEMENTATION INSTRUCTIONS FOR CLAUDE

Do not implement all tables at once.

Follow this order:

1. habits
2. habit_schedules
3. habit_logs
4. activity_sessions
5. quit_attempts
6. quit_events
7. routines
8. routine_habits
9. routine_logs
10. reminders
11. daily_reflections
12. app_settings

Future tables must remain documented but unimplemented until their respective features are approved.

Before implementation:

- Inspect the existing repository.
- Check whether a database already exists.
- Check the current project architecture.
- Avoid overwriting existing code.
- Ask for missing files rather than inventing existing schemas or class names.
- Discuss any schema changes that affect existing data.

After implementation:

- Create/update DATABASE_SCHEMA.md.
- Document every table and relationship.
- Document all migrations.
- Add database tests.
- Verify foreign-key enforcement.
- Test CRUD operations.
- Test deletion and archival behaviour.
- Test backup and restoration.
- Test date and timezone edge cases.

**Important:** This specification is the intended database design, not permission to implement every future feature immediately. Build incrementally and preserve compatibility with the existing HabitOS project.