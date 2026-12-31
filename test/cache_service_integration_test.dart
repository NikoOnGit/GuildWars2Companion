import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/database_configurations/base.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:guildwars2_companion/features/achievement/database_configurations/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/build/database_configurations/skill.dart';
import 'package:guildwars2_companion/features/build/database_configurations/traits.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';
import 'package:guildwars2_companion/features/item/database_configurations/item.dart';
import 'package:guildwars2_companion/features/item/database_configurations/mini.dart';
import 'package:guildwars2_companion/features/item/database_configurations/skin.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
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

class _Characters extends Fake implements CharacterService {
  @override
  Future<List<AccountTitle>> getTitles({bool forceRefresh = false}) async => [];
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
    'achievement mini details retain valid entries and retry malformed minis',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      dio.options.baseUrl = 'https://example.invalid';
      var recovered = false;
      final requests = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.uri.queryParameters['ids']!);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: recovered
                    ? [
                        {'id': 2, 'name': 'Recovered mini'},
                      ]
                    : [
                        {'id': 1, 'name': 'Available mini'},
                        {'id': 2, 'name': 7},
                      ],
              ),
            );
          },
        ),
      );
      final items = ItemService(dio: dio);
      await items.loadCachedData();
      final repository = AchievementRepository(
        achievementService: AchievementService(dio: dio),
        characterService: _Characters(),
        itemService: items,
      );
      final achievement = Achievement(
        id: 1,
        name: 'Mini collection',
        bits: [
          AchievementBits(type: 'Minipet', id: 1),
          AchievementBits(type: 'Minipet', id: 2),
        ],
      );
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.loaded, isTrue);
      expect(achievement.miniDetailsIncomplete, isTrue);
      expect(achievement.bits.first.mini!.name, 'Available mini');
      expect(achievement.bits.last.mini, isNull);
      recovered = true;
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.miniDetailsIncomplete, isFalse);
      expect(achievement.bits.last.mini!.name, 'Recovered mini');
      expect(requests.last, '2');
    },
  );

  test(
    'achievement skin details preserve partial results and retry missing skins',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      dio.options.baseUrl = 'https://example.invalid';
      var recovered = false;
      final requests = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.uri.queryParameters['ids']!);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: recovered ? 200 : 206,
                data: [
                  {
                    'id': recovered ? 2 : 1,
                    'name': recovered ? 'Recovered skin' : 'Available skin',
                    'type': 'Armor',
                    'rarity': 'Basic',
                  },
                ],
              ),
            );
          },
        ),
      );
      final items = ItemService(dio: dio);
      await items.loadCachedData();
      final repository = AchievementRepository(
        achievementService: AchievementService(dio: dio),
        characterService: _Characters(),
        itemService: items,
      );
      final achievement = Achievement(
        id: 1,
        name: 'Skin collection',
        bits: [
          AchievementBits(type: 'Skin', id: 1),
          AchievementBits(type: 'Skin', id: 2),
        ],
      );
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.loaded, isTrue);
      expect(achievement.skinDetailsIncomplete, isTrue);
      expect(achievement.bits.first.skin!.name, 'Available skin');
      expect(achievement.bits.last.skin, isNull);
      recovered = true;
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.skinDetailsIncomplete, isFalse);
      expect(achievement.bits.last.skin!.name, 'Recovered skin');
      expect(requests.last, '2');
    },
  );

  test(
    'achievement details retain a missing reward and retry the item lookup',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      dio.options.baseUrl = 'https://example.invalid';
      var recovered = false;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!recovered) {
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
                statusCode: 200,
                data: [
                  {
                    'id': 110644,
                    'name': 'Recovered reward',
                    'type': 'Consumable',
                    'rarity': 'Basic',
                    'level': 0,
                    'vendor_value': 1,
                  },
                ],
              ),
            );
          },
        ),
      );
      final items = ItemService(dio: dio);
      await items.loadCachedData();
      final repository = AchievementRepository(
        achievementService: AchievementService(dio: dio),
        characterService: _Characters(),
        itemService: items,
      );
      final achievement = Achievement(
        id: 9639,
        name: 'Hall of Monuments Mastery',
        rewards: [AchievementRewards(type: 'Item', id: 110644)],
      );
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.loaded, isTrue);
      expect(achievement.itemDetailsIncomplete, isTrue);
      expect(achievement.rewards.single.item, isNull);
      recovered = true;
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.itemDetailsIncomplete, isFalse);
      expect(achievement.rewards.single.item!.name, 'Recovered reward');
    },
  );

  test(
    'startup skips malformed public cache rows and repairs them on demand',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      final configs = <DatabaseConfiguration>[
        ItemConfiguration(),
        SkinConfiguration(),
        MiniConfiguration(),
        SkillConfiguration(),
        TraitConfiguration(),
      ];
      for (final config in configs) {
        final db = await openDatabaseWithMigration(
          await config.getPath(),
          config.migrationConfig,
        );
        final shared = <String, Object?>{
          'expiration_date': '29990101',
          'cache_version': config.migrationConfig.migrationScripts.length,
        };
        final fields = <String, Object?>{
          if (config.tableName == 'items' || config.tableName == 'skins') ...{
            'type': 'Consumable',
            'rarity': 'Basic',
          },
          if (config.tableName == 'items') ...{'level': 0, 'vendorValue': 1},
        };
        await db.insert(config.tableName, {
          ...shared,
          ...fields,
          'id': 1,
          'name': 'Valid ${config.tableName}',
        });
        await db.insert(config.tableName, {
          ...shared,
          ...fields,
          'id': 2,
          'name': config.tableName == 'skills' ? 'Invalid skill' : null,
          if (config.tableName == 'skills') 'facts': 'not valid json',
        });
        await db.close();
      }

      final requested = <String>[];
      dio.options.baseUrl = 'https://example.invalid';
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requested.add(
              '${options.uri.path}:${options.uri.queryParameters['ids']}',
            );
            final response = <String, Object?>{
              'id': 2,
              'name': 'Recovered',
              if (options.uri.path == '/items' ||
                  options.uri.path == '/skins') ...{
                'type': 'Consumable',
                'rarity': 'Basic',
              },
              if (options.uri.path == '/items') ...{
                'level': 0,
                'vendor_value': 1,
              },
            };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [response],
              ),
            );
          },
        ),
      );
      final items = ItemService(dio: dio);
      final builds = BuildService(dio: dio);
      await items.loadCachedData();
      await builds.loadCachedData();
      expect(await items.getCachedItemsCount(), 1);
      expect(await items.getCachedSkinsCount(), 1);
      expect(await items.getCachedMinisCount(), 1);
      expect(await builds.getCachedSkillsCount(), 1);
      expect(await builds.getCachedTraitsCount(), 1);
      for (final config in configs) {
        final db = await sqflite.openDatabase(await config.getPath());
        expect(await db.query(config.tableName), hasLength(2));
        await db.close();
      }
      expect((await items.getItems([1, 2])).map((item) => item.name), [
        'Valid items',
        'Recovered',
      ]);
      expect((await items.getSkins([1, 2])).map((skin) => skin.name), [
        'Valid skins',
        'Recovered',
      ]);
      expect((await items.getMinis([1, 2])).map((mini) => mini.name), [
        'Valid minis',
        'Recovered',
      ]);
      expect((await builds.getSkills([1, 2])).map((skill) => skill.name), [
        'Valid skills',
        'Recovered',
      ]);
      expect((await builds.getTraits([1, 2])).map((trait) => trait.name), [
        'Valid traits',
        'Recovered',
      ]);
      expect(requested.toSet(), {
        '/items:2',
        '/skins:2',
        '/minis:2',
        '/skills:2',
        '/traits:2',
      });
      for (final config in configs) {
        final db = await sqflite.openDatabase(await config.getPath());
        final repaired = await db.query(
          config.tableName,
          where: 'id = ?',
          whereArgs: [2],
        );
        expect(repaired.single['name'], 'Recovered');
        await db.close();
      }
    },
  );

  test(
    'cached-row recovery does not hide network errors for strict callers',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      dio.options.baseUrl = 'https://example.invalid';
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
          },
        ),
      );
      final items = ItemService(dio: dio);
      final builds = BuildService(dio: dio);
      await items.loadCachedData();
      await builds.loadCachedData();
      await expectLater(items.getItems([3]), throwsA(isA<DioException>()));
      await expectLater(items.getMinis([3]), throwsA(isA<DioException>()));
      await expectLater(builds.getSkills([3]), throwsA(isA<DioException>()));
      dio.interceptors.clear();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(requestOptions: options, statusCode: 200, data: [null]),
          ),
        ),
      );
      await expectLater(items.getItems([3]), throwsA(isA<TypeError>()));
      await expectLater(builds.getSkills([3]), throwsA(isA<TypeError>()));
    },
  );

  test(
    'unreadable item cache stays intact and reports the database error',
    () async {
      final previousPath = await sqflite.getDatabasesPath();
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      addTearDown(() => sqflite.databaseFactory.setDatabasesPath(previousPath));
      final config = ItemConfiguration();
      final dbPath = await config.getPath();
      final db = await sqflite.openDatabase(
        dbPath,
        version: config.migrationConfig.version,
        onCreate: (db, version) async {
          await db.execute('CREATE TABLE other (id INTEGER PRIMARY KEY)');
          await db.insert('other', {'id': 42});
        },
      );
      await db.close();
      await expectLater(
        ItemService(dio: dio).loadCachedData(),
        throwsA(isA<sqflite.DatabaseException>()),
      );
      expect(await File(dbPath).exists(), isTrue);
      final reopened = await sqflite.openDatabase(dbPath);
      expect(await reopened.query('other'), [
        {'id': 42},
      ]);
      await reopened.close();
    },
  );

  test(
    'per-request partial cache retains valid entries and retries rejected IDs',
    () async {
      final database = await openDatabaseWithMigration(
        await configuration.getPath(),
        configuration.migrationConfig,
      );
      await database.insert('entries', {
        'id': 1,
        'name': 'Cached',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      var recovered = false;
      final requested = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requested.add(options.uri.queryParameters['ids']!);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: recovered ? 200 : 206,
                data: recovered
                    ? [
                        {'id': 2, 'name': 'Recovered 2'},
                        {'id': 4, 'name': 'Recovered 4'},
                      ]
                    : [
                        {'id': 2, 'name': 'Duplicate A'},
                        {'id': 2, 'name': 'Duplicate B'},
                        {'id': 3, 'name': 'Valid'},
                        {'id': 99, 'name': 'Unexpected'},
                        null,
                      ],
              ),
            );
          },
        ),
      );
      final cache = createCache();
      await cache.load();
      final errors = <Object>[];
      final partial = await cache.getData([
        1,
        2,
        3,
        4,
      ], onFailure: (error, stackTrace) => errors.add(error));
      expect(partial.map((entry) => entry['id']), [1, 3]);
      expect(errors.length, 4);
      recovered = true;
      errors.clear();
      final complete = await cache.getData([
        1,
        2,
        3,
        4,
      ], onFailure: (error, stackTrace) => errors.add(error));
      expect(complete.map((entry) => entry['id']).toSet(), {1, 2, 3, 4});
      expect(requested.last.split(',').toSet(), {'2', '4'});
      expect(errors, isEmpty);
    },
  );

  test(
    'per-request partial cache preserves cached data on connection failure',
    () async {
      final database = await openDatabaseWithMigration(
        await configuration.getPath(),
        configuration.migrationConfig,
      );
      await database.insert('entries', {
        'id': 1,
        'name': 'Cached',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      var type = DioExceptionType.connectionError;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(DioException(requestOptions: options, type: type));
          },
        ),
      );
      final cache = createCache();
      await cache.load();
      final errors = <Object>[];
      final partial = await cache.getData([
        1,
        2,
      ], onFailure: (error, stackTrace) => errors.add(error));
      expect(partial.single['id'], 1);
      expect(errors.single, isA<DioException>());
      for (final fatal in [DioExceptionType.cancel, DioExceptionType.unknown]) {
        type = fatal;
        await expectLater(
          cache.getData([
            2,
          ], onFailure: (error, stackTrace) => errors.add(error)),
          throwsA(isA<DioException>()),
        );
      }
    },
  );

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
    'failed definition batch retains cached and later batches and retries',
    () async {
      final config = _AchievementConfiguration(await configuration.getPath());
      final database = await openDatabaseWithMigration(
        await config.getPath(),
        config.migrationConfig,
      );
      await database.insert('achievements', {
        ...Achievement(id: 1, name: 'Cached').toDb(),
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      final requests = <List<int>>[];
      final errors = <Object>[];
      var fail = true;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final ids = options.uri.queryParameters['ids']!
                .split(',')
                .map(int.parse)
                .toList();
            requests.add(ids);
            if (fail && ids.first == 2) {
              handler.reject(
                DioException.badResponse(
                  statusCode: 503,
                  requestOptions: options,
                  response: Response(requestOptions: options, statusCode: 503),
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [
                  for (final id in ids) {'id': id, 'name': 'Achievement $id'},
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
      final ids = List.generate(301, (index) => index + 1);
      await cache.load();
      final partial = await cache.getData(ids);
      expect(partial.map((entry) => entry.id), [
        1,
        ...List.generate(150, (i) => i + 152),
      ]);
      expect(errors.single, isA<DioException>());
      expect(requests, hasLength(2));
      fail = false;
      final recovered = await cache.getData(ids);
      expect(recovered.map((entry) => entry.id).toSet(), ids.toSet());
      expect(requests, hasLength(3));
      expect(requests.last, List.generate(150, (i) => i + 2));
    },
  );

  test(
    'invalid cached achievement is retained on disk and refetched',
    () async {
      final config = _AchievementConfiguration(await configuration.getPath());
      final database = await openDatabaseWithMigration(
        await config.getPath(),
        config.migrationConfig,
      );
      await database.insert('achievements', {
        'id': 1,
        'name': 'Broken',
        'bits': 'not json',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.insert('achievements', {
        ...Achievement(id: 2, name: 'Cached').toDb(),
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      final errors = <Object>[];
      var available = false;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!available) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {'id': 1, 'name': 'Recovered'},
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
      expect((await cache.getData([1, 2])).single.id, 2);
      final reopened = await openDatabaseWithMigration(
        await config.getPath(),
        config.migrationConfig,
      );
      expect(
        (await reopened.query(
          'achievements',
          where: 'id = ?',
          whereArgs: [1],
        )).single['bits'],
        'not json',
      );
      await reopened.close();
      expect(errors, hasLength(2));
      available = true;
      expect((await cache.getData([1, 2])).map((entry) => entry.id).toSet(), {
        1,
        2,
      });
    },
  );

  test(
    'connection failure stops subsequent batches but retains cached data',
    () async {
      final database = await openDatabaseWithMigration(
        await configuration.getPath(),
        configuration.migrationConfig,
      );
      await database.insert('entries', {
        'id': 1,
        'name': 'Cached',
        'expiration_date': '29990101',
        'cache_version': 1,
      });
      await database.close();
      final errors = <Object>[];
      var requests = 0;
      var failureType = DioExceptionType.connectionError;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests++;
            handler.reject(
              DioException(requestOptions: options, type: failureType),
            );
          },
        ),
      );
      final cache = CacheService<Map<String, dynamic>>(
        databaseConfiguration: configuration,
        fromJson: (json) => json,
        fromMap: (row) => row,
        toMap: (entry) => entry,
        idOf: (entry) => entry['id'] as int,
        url: 'https://example.invalid/entries?ids=',
        dio: dio,
        onInvalidEntry: (error, stackTrace) => errors.add(error),
      );
      await cache.load();
      expect(
        (await cache.getData(
          List.generate(301, (i) => i + 1),
        )).map((entry) => entry['id']),
        [1],
      );
      expect(requests, 1);
      expect(errors.single, isA<DioException>());
      final strict = createCache();
      await strict.load();
      await expectLater(strict.getData([2]), throwsA(isA<DioException>()));
      for (final type in [DioExceptionType.cancel, DioExceptionType.unknown]) {
        failureType = type;
        await expectLater(
          cache.getData([2]),
          throwsA(
            isA<DioException>().having((error) => error.type, 'type', type),
          ),
        );
      }
    },
  );

  test(
    'returned errors and malformed collections are reported per batch',
    () async {
      final errors = <Object>[];
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests++;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: requests == 1 ? 500 : 200,
                data: requests == 2 ? {} : <Object>[],
              ),
            );
          },
        ),
      );
      final cache = CacheService<Map<String, dynamic>>(
        databaseConfiguration: configuration,
        fromJson: (json) => json,
        fromMap: (row) => row,
        toMap: (entry) => entry,
        idOf: (entry) => entry['id'] as int,
        url: 'https://example.invalid/entries?ids=',
        dio: dio,
        onInvalidEntry: (error, stackTrace) => errors.add(error),
      );
      await cache.load();
      expect(await cache.getData(List.generate(301, (i) => i + 1)), isEmpty);
      expect(requests, 3);
      expect(errors[0], isA<DioException>());
      expect(errors[1], isA<FormatException>());
    },
  );

  test(
    'batches load in parallel and are saved before the slowest one ends',
    () async {
      final pending = <String, void Function()>{};
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final ids = options.uri.queryParameters['ids']!.split(',');
            void respond() => handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {'id': int.parse(ids.first), 'name': 'Entry'},
                ],
              ),
            );
            ids.first == '1' ? respond() : pending[ids.first] = respond;
          },
        ),
      );
      final cache = createCache();
      await cache.load();
      final result = cache.getData(List.generate(301, (i) => i + 1));

      Future<void> waitFor(Future<bool> Function() condition) async {
        for (var i = 0; i < 200 && !await condition(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(await condition(), isTrue);
      }

      await waitFor(() async => pending.length == 2);
      pending['301']!();
      await waitFor(() async => await cache.count() == 2);
      pending['151']!();
      expect((await result).map((entry) => entry['id']), [1, 151, 301]);
    },
  );

  test('rate limiting stops further requests and remains retryable', () async {
    final errors = <Object>[];
    var requests = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests++;
          handler.resolve(Response(requestOptions: options, statusCode: 429));
        },
      ),
    );
    final cache = CacheService<Map<String, dynamic>>(
      databaseConfiguration: configuration,
      fromJson: (json) => json,
      fromMap: (row) => row,
      toMap: (entry) => entry,
      idOf: (entry) => entry['id'] as int,
      url: 'https://example.invalid/entries?ids=',
      dio: dio,
      onInvalidEntry: (error, stackTrace) => errors.add(error),
    );
    await cache.load();
    expect(await cache.getData(List.generate(301, (i) => i + 1)), isEmpty);
    expect(requests, 1);
    expect((errors.single as DioException).response?.statusCode, 429);
  });

  test(
    'cache write errors propagate and cached entries remain retryable',
    () async {
      var failWrite = true;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {'id': 1, 'name': 'Downloaded'},
                ],
              ),
            );
          },
        ),
      );
      final cache = CacheService<Map<String, dynamic>>(
        databaseConfiguration: configuration,
        fromJson: (json) => json,
        fromMap: (row) => row,
        toMap: (entry) => {...entry, if (failWrite) 'unknown_column': 'bad'},
        idOf: (entry) => entry['id'] as int,
        url: 'https://example.invalid/entries?ids=',
        dio: dio,
        onInvalidEntry: (error, stackTrace) => fail('Unexpected: $error'),
      );
      await cache.load();
      await expectLater(
        cache.getData([1]),
        throwsA(isA<sqflite.DatabaseException>()),
      );
      expect(await cache.count(), 0);
      failWrite = false;
      expect((await cache.getData([1])).single['name'], 'Downloaded');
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
