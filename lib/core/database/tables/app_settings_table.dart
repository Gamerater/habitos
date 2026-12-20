import 'package:drift/drift.dart';
import 'package:habitos/core/database/converters.dart';

/// Key-value store for user preferences and app configuration.
///
/// A missing row means "not set". Values are always text; see
/// docs/DATABASE_SCHEMA.md for how booleans, lists, times and dates are
/// encoded.
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column> get primaryKey => {key};

  @override
  List<String> get customConstraints => [
        'CHECK (length(trim("key")) > 0)',
      ];
}
