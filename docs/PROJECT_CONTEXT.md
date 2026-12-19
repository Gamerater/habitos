# HabitOS: Project Context

## Overview
Offline-first habit-building and habit-quitting app. Local analytics and
transparent rule-based coaching. No backend, accounts, cloud, ads or paid APIs.
Android first; iOS compatibility considered (no Mac available, so iOS is untested).

## Constraints
- No budget, no paid services, no backend, no login.
- All data stays on-device; core features work fully offline.

## Stack (planned; only Flutter/Dart are installed so far)
Flutter, Dart, Drift (SQLite), Riverpod, fl_chart, flutter_local_notifications,
SharedPreferences, intl. IDE: VS Code + Android Studio.
Dependencies are added in the task that first uses them.

## Environment (verified 2026-12-19)
- Flutter 3.50.3 (stable), Dart 3.14.3
- Android SDK 36.1.0, JDK 25 (Android Studio bundled)
- Test device: Android emulator, Android 15 (API 35), id emulator-5554
- OS: Windows 11
- Local path: D:\Projects\habitOS\habitos
- Remote: https://github.com/Gamerater/habitos (branch: main)
- Application ID: - com.habitOS.habitos (confirmed by owner, 2026-12-19; mixed case kept deliberately)

## Folder structure (created in initial commit; contents still empty)
lib/main.dart
lib/core/{database,theme,notifications,utilities,constants}
lib/features/{today,habits,habit_quitting,routines,progress,insights,experiments,settings}
lib/services/{analytics_engine,recommendation_engine,habit_engine}
lib/models
lib/shared/widgets
docs/

## Major features
See project instructions (modules A-H). None implemented yet.

## Design
Source of truth: latest Google Stitch designs supplied by the owner.
Not yet provided. Existing design refinements must be preserved.

## Known limitations
- iOS cannot be built or tested (no Mac).