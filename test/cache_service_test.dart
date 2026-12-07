import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/features/build/database_configurations/skill.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqflite.databaseFactory = sqflite.databaseFactorySqflitePlugin;
  const channel = MethodChannel('com.tekartik.sqflite');

  test('cache loading waits for the database to finish closing', () async {
    final closing = Completer<void>();
    final closeStarted = Completer<void>();
    var openCount = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getDatabasesPath':
          return '/test/databases';
        case 'openDatabase':
          openCount++;
          return {'id': 1};
        case 'query':
          final sql = call.arguments['sql'] as String;
          if (sql == 'PRAGMA user_version') {
            return {
              'columns': ['user_version'],
              'rows': [
                [2],
              ],
            };
          }
          return {'columns': <String>[], 'rows': <List<dynamic>>[]};
        case 'update':
          return 0;
        case 'closeDatabase':
          closeStarted.complete();
          await closing.future;
          return null;
        default:
          throw StateError('Unexpected database method ${call.method}');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final cache = CacheService<int>(
      databaseConfiguration: SkillConfiguration(),
      fromJson: (_) => 0,
      fromMap: (_) => 0,
      toMap: (_) => {},
      idOf: (value) => value,
      url: '',
      dio: Dio(),
    );
    var finished = false;
    final loading = cache.load().then((_) => finished = true);
    final concurrentLoad = cache.load();

    await closeStarted.future;
    await Future<void>.delayed(Duration.zero);
    expect(finished, isFalse);
    expect(openCount, 1);

    closing.complete();
    await loading;
    await concurrentLoad;
    expect(finished, isTrue);
  });
}
