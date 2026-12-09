import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/database_configurations/base.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:guildwars2_companion/features/achievement/database_configurations/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/build/database_configurations/skill.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/item/database_configurations/item.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

class _CacheConfiguration extends DatabaseConfiguration {
  final String databasePath;

  _CacheConfiguration(this.databasePath)
    : super(
        name: 'cache.db',
        tableName: 'entries',
        migrationConfig: MigrationConfig(
          initializationScript: [
            'CREATE TABLE entries (id INTEGER PRIMARY KEY, name TEXT, '
                'expiration_date TEXT)',
          ],
          migrationScripts: [
            'ALTER TABLE entries ADD COLUMN cache_version INTEGER DEFAULT 1',
          ],
        ),
      );

  @override
  Future<String> getPath() async => databasePath;
}

class _SkillConfiguration extends SkillConfiguration {
  final String databasePath;

  _SkillConfiguration(this.databasePath);

  @override
  Future<String> getPath() async => databasePath;
}

class _ItemConfiguration extends ItemConfiguration {
  final String databasePath;

  _ItemConfiguration(this.databasePath);

  @override
  Future<String> getPath() async => databasePath;
}

class _AchievementConfiguration extends AchievementConfiguration {
  final String databasePath;

  _AchievementConfiguration(this.databasePath);

  @override
  Future<String> getPath() async => databasePath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ffi.sqfliteFfiInit();
  sqflite.databaseFactory = ffi.databaseFactoryFfi;

  late Directory directory;
  late _CacheConfiguration configuration;
  late Dio dio;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gw2_cache_test_');
    configuration = _CacheConfiguration(path.join(directory.path, 'cache.db'));
    dio = Dio();
  });

  tearDown(() async {
    dio.close();
    await directory.delete(recursive: true);
  });

  CacheService<Map<String, dynamic>> createCache({
    Map<String, dynamic> Function(Map<String, dynamic>)? fromMap,
  }) {
    return CacheService(
      databaseConfiguration: configuration,
      fromJson: (json) => json,
      fromMap: fromMap ?? (row) => row,
      toMap: (entry) => entry,
      idOf: (entry) => entry['id'] as int,
      url: 'https://example.invalid/entries?ids=',
      dio: dio,
    );
  }

  test(
    'achievement cache isolates invalid definitions and retries missing IDs',
    () async {
      final config = _AchievementConfiguration(await configuration.getPath());
      final errors = <Object>[];
      var valid = false;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final ids = options.uri.queryParameters['ids']!;
            if (ids == '3') {
              handler.reject(
                DioException.badResponse(
                  statusCode: 404,
                  requestOptions: options,
                  response: Response(requestOptions: options, statusCode: 404),
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 206,
                data: [
                  if (ids.contains('1')) {'id': 1, 'name': 'Available'},
                  if (ids.contains('2'))
                    {'id': 2, if (valid) 'name': 'Recovered'},
                ],
              ),
            );
          },
        ),
      );
      final cache = CacheService<Achievement>(
        databaseConfiguration: config,
        fromJson: Achievement.fromJson,
        fromMap: Achievement.fromDb,
        toMap: (entry) => entry.toDb(),
        idOf: (entry) => entry.id,
        url: 'https://example.invalid/achievements?ids=',
        dio: dio,
        onInvalidEntry: (error, stackTrace) => errors.add(error),
      );
      await cache.load();
      expect((await cache.getData([1, 2])).map((entry) => entry.id), [1]);
      expect(errors, hasLength(1));
      valid = true;
      expect((await cache.getData([1, 2])).map((entry) => entry.id), [1, 2]);
      expect(await cache.getData([3]), isEmpty);
      expect(errors, hasLength(2));
    },
  );

  test(
    'loads valid stored entries once and removes expired or old entries',
    () async {
      final database = await openDatabaseWithMigration(
        await configuration.getPath(),
        configuration.migrationConfig,
      );
      await database.insert('entries', {
        'id': 1,
        'name': 'cached',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.insert('entries', {
        'id': 2,
        'name': 'expired',
        'expiration_date': '20000101',
        'cache_version': 1,
      });
      await database.insert('entries', {
        'id': 3,
        'name': 'old',
        'expiration_date': '29990101',
        'cache_version': 0,
      });
      await database.close();

      final cache = createCache();
      await cache.load();
      expect(await cache.count(), 1);
      expect((await cache.getData([1])).single['name'], 'cached');

      final reopened = await openDatabaseWithMigration(
        await configuration.getPath(),
        configuration.migrationConfig,
      );
      expect((await reopened.query('entries')).map((row) => row['id']), [1]);
      await reopened.update('entries', {'name': 'changed on disk'});
      await reopened.close();

      await cache.load();
      expect((await cache.getData([1])).single['name'], 'cached');
    },
  );

  test('failed loading preserves the database and permits a retry', () async {
    final database = await openDatabaseWithMigration(
      await configuration.getPath(),
      configuration.migrationConfig,
    );
    await database.insert('entries', {
      'id': 1,
      'name': 'cached',
      'expiration_date': '29990101',
      'cache_version': 1,
    });
    await database.close();

    var fail = true;
    final cache = createCache(
      fromMap: (row) {
        if (fail) {
          throw StateError('Invalid cache entry');
        }
        return row;
      },
    );

    await expectLater(cache.load(), throwsStateError);
    expect(await File(await configuration.getPath()).exists(), isTrue);
    fail = false;
    await cache.load();
    expect((await cache.getData([1])).single['name'], 'cached');
  });

  test('cleanup failures do not delete the existing database', () async {
    final databasePath = await configuration.getPath();
    final database = await sqflite.openDatabase(
      databasePath,
      version: configuration.migrationConfig.version,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE other (id INTEGER PRIMARY KEY)');
        await db.insert('other', {'id': 42});
      },
    );
    await database.close();

    await expectLater(
      createCache().load(),
      throwsA(isA<sqflite.DatabaseException>()),
    );

    expect(await File(databasePath).exists(), isTrue);
    final reopened = await sqflite.openDatabase(databasePath);
    expect(await reopened.query('other'), [
      {'id': 42},
    ]);
    await reopened.close();
  });

  test('loads an existing skill cache entry with optional fields', () async {
    final config = _SkillConfiguration(await configuration.getPath());
    final database = await openDatabaseWithMigration(
      await config.getPath(),
      config.migrationConfig,
    );
    await database.insert('skills', {
      'id': 42,
      'name': 'Cached skill',
      'expiration_date': '29990101',
      'cache_version': 1,
    });
    await database.close();

    final cache = CacheService<SkillTrait>(
      databaseConfiguration: config,
      fromJson: SkillTrait.fromJson,
      fromMap: SkillTrait.fromDb,
      toMap: (skill) => skill.toDb(),
      idOf: (skill) => skill.id,
      url: 'https://example.invalid/skills?ids=',
      dio: dio,
    );
    await cache.load();

    final skill = (await cache.getData([42])).single;
    expect(skill.name, 'Cached skill');
    expect(skill.facts, isEmpty);
    expect(skill.traitedFacts, isEmpty);
  });

  test('loads a legacy item cache row with absent optional fields', () async {
    final config = _ItemConfiguration(await configuration.getPath());
    final database = await openDatabaseWithMigration(
      await config.getPath(),
      config.migrationConfig,
    );
    await database.insert('items', {
      'id': 42,
      'name': 'Cached item',
      'type': 'Consumable',
      'rarity': 'Basic',
      'level': 0,
      'vendorValue': 1,
      'expiration_date': '29990101',
      'cache_version': 2,
    });
    await database.close();

    final cache = CacheService<Item>(
      databaseConfiguration: config,
      fromJson: Item.fromJson,
      fromMap: Item.fromDb,
      toMap: (item) => item.toDb(),
      idOf: (item) => item.id,
      url: 'https://example.invalid/items?ids=',
      dio: dio,
    );
    await cache.load();

    final item = (await cache.getData([42])).single;
    expect(item.name, 'Cached item');
    expect(item.flags, isEmpty);
    expect(item.description, isNull);
    expect(item.details.durationMs, isNull);
  });

  test(
    'account hydration cannot mutate shared achievement definitions',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      final config = AchievementConfiguration();
      final database = await openDatabaseWithMigration(
        await config.getPath(),
        config.migrationConfig,
      );
      await database.insert('achievements', {
        'id': 42,
        'name': 'Shared definition',
        'prerequisites': '1',
        'bits': '[{"type":"Text","text":"Original bit"}]',
        'tiers': '[{"count":10,"points":1}]',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      final service = AchievementService(dio: dio);
      await service.loadCachedData();
      final first = (await service.getAchievements([42])).single;
      first.progress = AchievementProgress(id: 42, done: true);
      first.loaded = true;
      first.favorite = true;
      first.categoryName = 'First account category';
      first.prerequisites.add(2);
      first.bits.single.text = 'First account bit';
      first.tiers.single.points = 99;

      final second = (await service.getAchievements([42])).single;
      expect(second.progress, isNull);
      expect(second.loaded, isFalse);
      expect(second.favorite, isFalse);
      expect(second.categoryName, isNull);
      expect(second.prerequisites, [1]);
      expect(second.bits.single.text, 'Original bit');
      expect(second.tiers.single.points, 1);
      expect(await service.getCachedAchievementsCount(), 1);
    },
  );

  test('loads an achievement cache row with no prerequisites', () async {
    final config = _AchievementConfiguration(await configuration.getPath());
    final database = await openDatabaseWithMigration(
      await config.getPath(),
      config.migrationConfig,
    );
    await database.insert('achievements', {
      'id': 1,
      'name': 'Cached achievement',
      'tiers': '[{"count":10,"points":1}]',
      'expiration_date': '29990101',
      'cache_version': 1,
    });
    await database.close();

    final cache = CacheService<Achievement>(
      databaseConfiguration: config,
      fromJson: Achievement.fromJson,
      fromMap: Achievement.fromDb,
      toMap: (achievement) => achievement.toDb(),
      idOf: (achievement) => achievement.id,
      url: 'https://example.invalid/achievements?ids=',
      dio: dio,
    );
    await cache.load();

    final achievement = (await cache.getData([1])).single;
    expect(achievement.name, 'Cached achievement');
    expect(achievement.prerequisites, isEmpty);
    expect(achievement.tiers.single.points, 1);
  });
}
