import 'package:drift/drift.dart';
import 'package:habitos/models/db_enum.dart';

/// Stores a [DbEnum] as its [DbEnum.dbValue] string (e.g. `selected_weekdays`).
class DbEnumConverter<T extends DbEnum> extends TypeConverter<T, String> {
  const DbEnumConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) {
    for (final value in values) {
      if (value.dbValue == fromDb) return value;
    }
    throw ArgumentError.value(fromDb, 'fromDb', 'Unknown $T value in database');
  }

  @override
  String toSql(T value) => value.dbValue;
}

/// Stores a [DateTime] as UTC Unix milliseconds (INTEGER).
///
/// Drift's built-in DateTime column keeps whole seconds only; timers need
/// millisecond precision.
class UtcMillisConverter extends TypeConverter<DateTime, int> {
  const UtcMillisConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
