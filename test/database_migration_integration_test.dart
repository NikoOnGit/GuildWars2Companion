import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:guildwars2_companion/features/account/database_configurations/token.dart';
import 'package:guildwars2_companion/features/event/database_configurations/notification.dart';
import 'package:guildwars2_companion/features/item/database_configurations/item.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

void main() {
  ffi.sqfliteFfiInit();
  sqflite.databaseFactory = ffi.databaseFactoryFfi;

  group('Database migration integration', () {
    late Directory directory;
    sqflite.Database? database;
    late String databasePath;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('gw2_migration_test_');
      databasePath = path.join(directory.path, 'test.db');
    });

    tearDown(() async {
      if (database?.isOpen ?? false) {
        await database!.close();
      }
      await directory.delete(recursive: true);
    });

    test('preserves existing account tokens', () async {
      database = await sqflite.openDatabase(
        databasePath,
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE tokens(id INTEGER PRIMARY KEY, name TEXT, token TEXT, date TEXT)',
        ),
      );
      await database!.insert('tokens', {
        'id': 1,
        'name': 'Test account',
        'token': 'test-token',
        'date': '2020-01-01',
      });
      await database!.close();

      database = await openDatabaseWithMigration(
          databasePath, TokenConfiguration.config);

      expect(await database!.getVersion(), 1);
      expect(await database!.query('tokens'), [
        {
          'id': 1,
          'name': 'Test account',
          'token': 'test-token',
          'date': '2020-01-01'
        },
      ]);
    });

    test('preserves existing scheduled notification records', () async {
      database = await sqflite.openDatabase(
        databasePath,
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE notifications(id INTEGER PRIMARY KEY, type INTEGER, '
          'event_id TEXT, event_name TEXT, date_time INTEGER, '
          'spawn_date_time INTEGER, offset INTEGER)',
        ),
      );
      final record = {
        'id': 42,
        'type': 1,
        'event_id': 'example-event',
        'event_name': 'Test event',
        'date_time': 30000000,
        'spawn_date_time': 30000010,
        'offset': 10,
      };
      await database!.insert('notifications', record);
      await database!.close();

      database = await openDatabaseWithMigration(
          databasePath, NotificationConfiguration.config);

      expect(await database!.getVersion(), 1);
      expect(await database!.query('notifications'), [record]);
    });

    test('upgrades an old cache schema without losing its rows', () async {
      final config = ItemConfiguration().migrationConfig;
      database = await sqflite.openDatabase(
        databasePath,
        version: 1,
        onCreate: (db, version) async {
          for (final script in config.initializationScript) {
            await db.execute(script);
          }
        },
      );
      await database!.insert('items', {'id': 1, 'name': 'Test item'});
      await database!.close();

      database = await openDatabaseWithMigration(databasePath, config);

      expect(await database!.getVersion(), config.version);
      final rows = await database!.query('items');
      expect(rows.single['id'], 1);
      expect(rows.single['name'], 'Test item');
      expect(rows.single['cache_version'], 1);
      expect(rows.single.containsKey('flags'), isTrue);
    });

    test('creates a new database with all migration columns', () async {
      final config = ItemConfiguration().migrationConfig;
      database = await openDatabaseWithMigration(databasePath, config);

      expect(await database!.getVersion(), config.version);
      final columns = await database!.rawQuery('PRAGMA table_info(items)');
      final names = columns.map((column) => column['name']).toList();
      expect(names, containsAll(['cache_version', 'flags']));
    });
  });
}
