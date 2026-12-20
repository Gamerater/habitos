# Known Issues

1. Stage 1 database code has not been compiled or run yet (build_runner, analyze, tests pending).
2. Android automatic backup may copy app data to the user's Google account unless disabled in AndroidManifest.xml.
   Conflicts with the "never leaves your device" promise. Fix in the backup/privacy task; needs AndroidManifest.xml.
3. Repo has no README.md (deleted in remote commit d1a3a03). Add later.
4. Spec open questions: `lapse` vs `relapse` semantics (which ends a quit attempt); points_ledger and achievements
   tables conflict with the "no artificial gamification" principle.
5. In-memory SQLite in tests may need a SQLite library available on Windows. Report if tests fail to load it.
