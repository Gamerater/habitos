/// Implemented by enums that are stored in SQLite as TEXT.
///
/// [dbValue] is the exact string written to the database and to backup files.
/// Never change an existing value without writing a migration.
abstract interface class DbEnum {
  String get dbValue;
}
