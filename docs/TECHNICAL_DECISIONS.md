# Technical Decisions

## TD-001: Add dependencies per task
- Problem: Adding the full stack upfront bloats pubspec with unused packages.
- Options: add everything now / add per feature.
- Decision: add each package in the task that first uses it.
- Trade-off: slightly more pubspec edits, but a cleaner dependency tree.

## TD-002: Develop and test on Android only
- Problem: No Mac, so iOS cannot be built.
- Decision: keep the ios/ folder for future compatibility; test on Android.
- Trade-off: iOS-specific issues (e.g. notification permissions) stay
  undiscovered until a Mac or cloud build is available.

  ## TD-003: Keep application ID com.habitOS.habitos
- Problem: Mixed-case IDs are unconventional; the ID is permanent after release.
- Options: lowercase (com.gamerater.habitos) / keep com.habitOS.habitos.
- Decision: keep com.habitOS.habitos (owner's choice).
- Trade-off: slight risk with tools that assume lowercase; casing must be
  identical everywhere the ID appears.