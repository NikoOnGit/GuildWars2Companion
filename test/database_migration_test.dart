import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:sqflite/sqflite.dart';

class RecordingDatabase extends Fake implements Database {
  final statements = <String>[];

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {
    statements.add(sql);
  }
}

void main() {
  group('Database migration', () {
    late RecordingDatabase database;
    late MigrationConfig config;

    setUp(() {
      database = RecordingDatabase();
      config = MigrationConfig(
        initializationScript: ['create table'],
        migrationScripts: ['first migration', 'second migration'],
      );
    });

    test('creates the latest schema in order', () async {
      await config.create(database, config.version);

      expect(config.version, 3);
      expect(database.statements, [
        'create table',
        'first migration',
        'second migration',
      ]);
    });

    test('upgrades from an intermediate version without rerunning old scripts',
        () async {
      await config.upgrade(database, 2, config.version);

      expect(database.statements, ['second migration']);
    });

    test('upgrades from the initial schema in order', () async {
      await config.upgrade(database, 1, config.version);

      expect(database.statements, ['first migration', 'second migration']);
    });

    test('creates a database with no migrations', () async {
      final initialConfig = MigrationConfig(
        initializationScript: ['create table'],
        migrationScripts: [],
      );

      await initialConfig.create(database, initialConfig.version);

      expect(initialConfig.version, 1);
      expect(database.statements, ['create table']);
    });

    test('rejects invalid upgrade versions without executing scripts',
        () async {
      await expectLater(
          config.upgrade(database, 0, config.version), throwsStateError);
      expect(database.statements, isEmpty);
    });
  });
}
