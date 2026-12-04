import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/features/build/database_configurations/skill.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.tekartik.sqflite');

  test('cache loading waits for the database to finish closing', () async {
    final closing = Completer<void>();
    final closeStarted = Completer<void>();
    channel.setMockMethodCallHandler((call) async {
      switch (call.method) {
        case 'getDatabasesPath':
          return '/test/databases';
        case 'openDatabase':
          return {'id': 1};
        case 'query':
          final sql = call.arguments['sql'] as String;
          if (sql == 'PRAGMA user_version') {
            return {
              'columns': ['user_version'],
              'rows': [
                [2]
              ]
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
    addTearDown(() => channel.setMockMethodCallHandler(null));

    final cache = CacheService<int>(
      databaseConfiguration: SkillConfiguration(),
      fromJson: (_) => 0,
      fromMap: (_) => 0,
      toMap: (_) => {},
      findById: (_, __) => null,
      url: '',
      dio: null,
    );
    var finished = false;
    final loading = cache.load().then((_) => finished = true);

    await closeStarted.future;
    await Future<void>.delayed(Duration.zero);
    expect(finished, isFalse);

    closing.complete();
    await loading;
    expect(finished, isTrue);
  });
}
