import 'dart:io';

import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/database_configurations/base.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';

class CacheService<T> {
  List<T> _data = [];

  final DatabaseConfiguration databaseConfiguration;
  final T Function(Map<String, dynamic>) fromJson;
  final T Function(Map<String, dynamic>) fromMap;
  final Map<String, dynamic> Function(T) toMap;
  final int Function(T) idOf;
  final String url;
  final Dio dio;

  CacheService({
    required this.databaseConfiguration,
    required this.fromJson,
    required this.fromMap,
    required this.toMap,
    required this.idOf,
    required this.url,
    required this.dio,
  });

  Future<void> load() async {
    return;

    Database database = await _getDatabase(clearInvalid: true);

    final List<Map<String, dynamic>> data = await database.query(
      databaseConfiguration.tableName,
    );
    _data = List.generate(data.length, (i) => fromMap(data[i]));

    await database.close();

    return;
  }

  Future<void> clear() async {
    Database database = await _getDatabase();

    await database.delete(databaseConfiguration.tableName);

    _data.clear();

    await database.close();

    return;
  }

  Future<int> count() async {
    return _data.length;
  }

  Future<List<T>> getData(List<int> ids) async {
    List<T> data = [];
    List<int> newIds = [];

    ids.forEach((id) {
      final object = _findById(id);

      if (object != null) {
        data.add(object);
      } else {
        newIds.add(id);
      }
    });

    if (newIds.isNotEmpty) {
      data.addAll(await _getNewData(newIds));
    }

    return data;
  }

  T? _findById(int id) {
    for (final object in _data) {
      if (idOf(object) == id) {
        return object;
      }
    }

    return null;
  }

  Future<List<T>> _getNewData(List<int> ids) async {
    List<String> idsStringList = Urls.divideIdLists(ids);
    List<T> data = [];

    for (var idsString in idsStringList) {
      final response = await dio.get(url + idsString);

      if (response.statusCode == 200 || response.statusCode == 206) {
        List responseData = response.data;
        data.addAll(responseData.map((a) => fromJson(a)));
        continue;
      }

      if (response.statusCode != 404) {
        throw Exception(
          "Failed to get ${databaseConfiguration.tableName} with ids $idsString",
        );
      }
    }

    if (data.length == 0) {
      return [];
    }

    Database database = await _getDatabase();

    String expirationDate = DateFormat(
      'yyyyMMdd',
    ).format(DateTime.now().add(Duration(days: 31)).toUtc());
    int version = databaseConfiguration.migrationConfig.migrationScripts.length;

    Batch batch = database.batch();

    data.forEach((object) {
      Map<String, dynamic> map = toMap(object);

      map['expiration_date'] = expirationDate;
      map['cache_version'] = version;

      batch.insert(
        databaseConfiguration.tableName,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });

    await batch.commit(noResult: true);

    await database.close();

    _data.addAll(data);

    return data;
  }

  Future<Database> _getDatabase({bool clearInvalid = false}) async {
    try {
      Database database = await openDatabaseWithMigration(
        await databaseConfiguration.getPath(),
        databaseConfiguration.migrationConfig,
      );

      if (clearInvalid) {
        await _clearInvalidExpiredObjects(database: database);
      }

      return database;
    } catch (exception) {
      try {
        print('Deleting ${databaseConfiguration.tableName} database');

        await File(await databaseConfiguration.getPath()).delete();

        Database database = await openDatabaseWithMigration(
          await databaseConfiguration.getPath(),
          databaseConfiguration.migrationConfig,
        );

        if (clearInvalid) {
          await _clearInvalidExpiredObjects(database: database);
        }

        return database;
      } catch (_) {
        throw exception;
      }
    }
  }

  Future<void> _clearInvalidExpiredObjects({required Database database}) async {
    DateTime now = DateTime.now().toUtc();

    int deleted = await database.delete(
      databaseConfiguration.tableName,
      where: "expiration_date <= ? OR cache_version < ?",
      whereArgs: [
        DateFormat('yyyyMMdd').format(now),
        databaseConfiguration.migrationConfig.migrationScripts.length,
      ],
    );

    if (deleted > 0) {
      print('Deleted $deleted objects from ${databaseConfiguration.tableName}');
    }
  }
}
