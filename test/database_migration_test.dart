import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:mockito/mockito.dart';
import 'package:sqflite/sqflite.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  group('Database migration', () {
    MockDatabase database;
    MigrationConfig config;

    setUp(() {
      database = MockDatabase();
      when(database.execute(any)).thenAnswer((_) async {});
      config = MigrationConfig(
        initializationScript: ['create table'],
        migrationScripts: ['first migration', 'second migration'],
      );
    });

    test('creates the latest schema in order', () async {
      await config.create(database, config.version);

      expect(config.version, 3);
      verifyInOrder([
        database.execute('create table'),
        database.execute('first migration'),
        database.execute('second migration'),
      ]);
    });

    test('upgrades from an intermediate version without rerunning old scripts',
        () async {
      await config.upgrade(database, 2, config.version);

      verify(database.execute('second migration')).called(1);
      verifyNever(database.execute('create table'));
      verifyNever(database.execute('first migration'));
    });

    test('upgrades from the initial schema in order', () async {
      await config.upgrade(database, 1, config.version);

      verifyInOrder([
        database.execute('first migration'),
        database.execute('second migration'),
      ]);
      verifyNever(database.execute('create table'));
    });

    test('creates a database with no migrations', () async {
      final initialConfig = MigrationConfig(
        initializationScript: ['create table'],
        migrationScripts: [],
      );

      await initialConfig.create(database, initialConfig.version);

      expect(initialConfig.version, 1);
      verify(database.execute('create table')).called(1);
    });

    test('rejects invalid upgrade versions without executing scripts',
        () async {
      await expectLater(
          config.upgrade(database, 0, config.version), throwsStateError);
      verifyNever(database.execute(any));
    });
  });
}
