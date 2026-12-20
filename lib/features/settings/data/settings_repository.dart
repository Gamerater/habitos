import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:habitos/core/database/app_database.dart';

/// Reads and writes the app_settings key-value table.
///
/// This class only stores and retrieves values. Validating specific settings
/// (for example a name's length or a date of birth) belongs to the feature
/// that owns the setting.
class SettingsRepository {
  SettingsRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// The stored text, or null when the setting has never been set.
  Future<String?> getString(String key) async {
    _checkKey(key);
    final query = _db.select(_db.appSettings)..where((s) => s.key.equals(key));
    final row = await query.getSingleOrNull();
    return row?.value;
  }

  Future<void> setString(String key, String value) async {
    _checkKey(key);
    await _db.into(_db.appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: key,
            value: value,
            updatedAt: _clock().toUtc(),
          ),
        );
  }

  /// Deletes a setting so it reads as "not set" again.
  Future<void> remove(String key) async {
    _checkKey(key);
    await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
  }

  /// The stored boolean, or null if unset or unreadable.
  Future<bool?> getBool(String key) async {
    final raw = await getString(key);
    return switch (raw) {
      'true' => true,
      'false' => false,
      _ => null,
    };
  }

  Future<void> setBool(String key, bool value) =>
      setString(key, value ? 'true' : 'false');

  /// The stored list, or null if unset or unreadable.
  Future<List<String>?> getStringList(String key) async {
    final raw = await getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List && decoded.every((item) => item is String)) {
        return List<String>.from(decoded);
      }
    } on FormatException {
      // Fall through: unreadable data reads as "not set".
    }
    return null;
  }

  Future<void> setStringList(String key, List<String> values) =>
      setString(key, jsonEncode(values));

  /// Writes several settings in one transaction. A null value removes that
  /// setting. If any entry fails, none of them are written.
  Future<void> setMany(Map<String, String?> values) {
    return _db.transaction(() async {
      for (final entry in values.entries) {
        final value = entry.value;
        if (value == null) {
          await remove(entry.key);
        } else {
          await setString(entry.key, value);
        }
      }
    });
  }

  /// Every stored setting (used by export and backup).
  Future<Map<String, String>> getAll() async {
    final rows = await _db.select(_db.appSettings).get();
    return {for (final row in rows) row.key: row.value};
  }

  void _checkKey(String key) {
    if (key.trim().isEmpty) {
      throw ArgumentError.value(key, 'key', 'A setting key cannot be blank.');
    }
  }
}
