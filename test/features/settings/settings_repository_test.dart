import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/core/constants/setting_keys.dart';
import 'package:habitos/core/database/app_database.dart';
import 'package:habitos/features/settings/data/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026, 12, 20, 9, 30, 0, 456);
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db, clock: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  test('an unset setting reads as null', () async {
    expect(await repo.getString('theme'), isNull);
    expect(await repo.getBool('onboarding_completed'), isNull);
    expect(await repo.getStringList('focus_areas'), isNull);
  });

  test('stores text and overwrites it without creating a second row',
      () async {
    await repo.setString('theme', 'dark');
    expect(await repo.getString('theme'), 'dark');

    now = DateTime.utc(2026, 12, 21, 8, 0);
    await repo.setString('theme', 'light');

    expect(await repo.getString('theme'), 'light');
    final rows = await db.select(db.appSettings).get();
    expect(rows, hasLength(1));
    expect(rows.single.updatedAt, DateTime.utc(2026, 12, 21, 8, 0));
  });

  test('updatedAt keeps UTC millisecond precision', () async {
    await repo.setString('theme', 'dark');
    final row = await db.select(db.appSettings).getSingle();
    expect(row.updatedAt, now);
    expect(row.updatedAt.millisecond, 456);
  });

  test('remove makes a setting unset again', () async {
    await repo.setString('theme', 'dark');
    await repo.remove('theme');
    expect(await repo.getString('theme'), isNull);
    await repo.remove('theme'); // Removing a missing key is harmless.
  });

  test('booleans round-trip and unreadable values read as null', () async {
    await repo.setBool('a', true);
    await repo.setBool('b', false);
    expect(await repo.getBool('a'), isTrue);
    expect(await repo.getBool('b'), isFalse);

    await repo.setString('c', 'maybe');
    expect(await repo.getBool('c'), isNull);
  });

  test('string lists round-trip, including awkward characters', () async {
    final awkward = ['Build routines', 'Quit, slowly', 'Say "hi"', 'ü'];
    await repo.setStringList('focus_areas', awkward);
    expect(await repo.getStringList('focus_areas'), awkward);

    await repo.setStringList('empty', []);
    expect(await repo.getStringList('empty'), isEmpty);
  });

  test('unreadable list data reads as null', () async {
    await repo.setString('x', '{"not": "a list"}');
    await repo.setString('y', 'not json at all');
    await repo.setString('z', '[1, 2]');
    expect(await repo.getStringList('x'), isNull);
    expect(await repo.getStringList('y'), isNull);
    expect(await repo.getStringList('z'), isNull);
  });

  test('setMany writes, overwrites and removes in one go', () async {
    await repo.setString('old', 'value');
    await repo.setMany({
      SettingKeys.displayName: 'Maya',
      SettingKeys.morningStart: '07:00',
      'old': null,
    });
    expect(await repo.getAll(), {
      SettingKeys.displayName: 'Maya',
      SettingKeys.morningStart: '07:00',
    });
  });

  test('setMany writes nothing if one entry fails', () async {
    await expectLater(
      repo.setMany({'first': 'written?', '  ': 'blank key'}),
      throwsArgumentError,
    );
    expect(await repo.getString('first'), isNull);
    expect(await db.select(db.appSettings).get(), isEmpty);
  });

  test('blank keys are rejected', () async {
    await expectLater(repo.setString('   ', 'x'), throwsArgumentError);
    await expectLater(repo.getString(''), throwsArgumentError);
  });

  test('the database itself rejects a blank key written with raw SQL',
      () async {
    await expectLater(
      db.customStatement(
        "INSERT INTO app_settings (key, value, updated_at) VALUES ('  ', 'x', 0)",
      ),
      throwsA(anything),
    );
  });

  test('setting key constants are unique and non-blank', () {
    expect(SettingKeys.all.toSet(), hasLength(SettingKeys.all.length));
    expect(SettingKeys.all.every((key) => key.trim().isNotEmpty), isTrue);
  });
}
