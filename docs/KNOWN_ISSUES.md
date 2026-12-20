# Known Issues

1. Android automatic backup may copy app data to the user's Google account unless disabled in AndroidManifest.xml.
   Conflicts with the "never leaves your device" promise (and now matters more: name and date of birth are stored).
   Fix in the backup/privacy task; needs AndroidManifest.xml.
2. Repo has no README.md (deleted in remote commit d1a3a03). Add later.
3. Spec open questions: `lapse` vs `relapse` semantics (which ends a quit attempt); points_ledger and achievements
   tables conflict with the "no artificial gamification" principle.
4. Transitive packages sqlite3_flutter_libs 0.6.0+eol and sqlcipher_flutter_libs 0.7.0+eol came in via drift_flutter.
   Believed harmless; the default app still builds on the emulator.
5. drift_schemas/drift_schema_v1.json must exist (saved before the v2 code change). If it is missing, the
   migration test cannot be generated.
