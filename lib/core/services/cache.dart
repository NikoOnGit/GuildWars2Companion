import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/database_configurations/base.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';

class CacheService<T> {
  List<T> _data = [];
  bool _loaded = false;
  Future<void>? _loading;

  final DatabaseConfiguration databaseConfiguration;
  final T Function(Map<String, dynamic>) fromJson;
  final T Function(Map<String, dynamic>) fromMap;
  final Map<String, dynamic> Function(T) toMap;
  final int Function(T) idOf;
  final String url;
  final Dio dio;
  final void Function(Object error, StackTrace stackTrace)? onInvalidEntry;
  final void Function(Object error, StackTrace stackTrace)?
  onInvalidCachedEntry;

  CacheService({
    required this.databaseConfiguration,
    required this.fromJson,
    required this.fromMap,
    required this.toMap,
    required this.idOf,
    required this.url,
    required this.dio,
    this.onInvalidEntry,
    this.onInvalidCachedEntry,
  });

  Future<void> load() {
    if (_loaded) {
      return Future.value();
    }
    return _loading ??= _load();
  }

  Future<void> _load() async {
    final invalidCachedEntry = onInvalidCachedEntry ?? onInvalidEntry;
    try {
      final database = await _getDatabase(clearInvalid: true);
      final data = <T>[];
      try {
        final rows = await database.query(databaseConfiguration.tableName);
        for (final row in rows) {
          try {
            data.add(fromMap(row));
          } on TypeError catch (error, stackTrace) {
            if (invalidCachedEntry == null) rethrow;
            invalidCachedEntry(error, stackTrace);
          } on FormatException catch (error, stackTrace) {
            if (invalidCachedEntry == null) rethrow;
            invalidCachedEntry(error, stackTrace);
          }
        }
      } finally {
        await database.close();
      }
      _data = data;
      _loaded = true;
    } finally {
      _loading = null;
    }
  }

  Future<void> clear() async {
    final loading = _loading;
    if (loading != null) {
      await loading;
    }
    Database database = await _getDatabase();

    await database.delete(databaseConfiguration.tableName);

    _data.clear();

    await database.close();

    return;
  }

  Future<int> count() async {
    return _data.length;
  }

  Future<List<T>> getData(
    List<int> ids, {
    void Function(Object error, StackTrace stackTrace)? onFailure,
  }) async {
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
      data.addAll(
        await _getNewData(
          newIds,
          onFailure: onFailure ?? onInvalidEntry,
          validateIds: onFailure != null,
        ),
      );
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

  Future<List<T>> _getNewData(
    List<int> ids, {
    required void Function(Object error, StackTrace stackTrace)? onFailure,
    required bool validateIds,
  }) async {
    List<String> idsStringList = Urls.divideIdLists(ids);
    List<T> data = [];
    final requested = ids.toSet();
    final seen = <int>{};
    final duplicates = <int>{};

    for (var idsString in idsStringList) {
      Response response;
      try {
        response = await dio.get(url + idsString);
      } on DioException catch (error, stackTrace) {
        if (onFailure == null ||
            error.type == DioExceptionType.cancel ||
            error.type == DioExceptionType.unknown) {
          rethrow;
        }
        onFailure(error, stackTrace);
        final status = error.response?.statusCode;
        if (status == null || status == 401 || status == 403 || status == 429) {
          break;
        }
        continue;
      }

      if (response.statusCode == 200 || response.statusCode == 206) {
        if (response.statusCode == 206 && validateIds) {
          onFailure!(
            FormatException('Incomplete $url response'),
            StackTrace.current,
          );
        }
        if (response.data is! List && onFailure != null) {
          final error = FormatException(
            'Invalid ${databaseConfiguration.tableName} response',
          );
          onFailure(error, StackTrace.current);
          continue;
        }
        final List responseData = response.data;
        for (final value in responseData) {
          try {
            final item = fromJson(value as Map<String, dynamic>);
            if (validateIds) {
              final id = idOf(item);
              if (!requested.contains(id)) {
                onFailure!(
                  FormatException('Unexpected $url id $id'),
                  StackTrace.current,
                );
                continue;
              }
              if (!seen.add(id)) {
                duplicates.add(id);
                onFailure!(
                  FormatException('Duplicate $url id $id'),
                  StackTrace.current,
                );
                continue;
              }
            }
            data.add(item);
          } on TypeError catch (error, stackTrace) {
            if (onFailure == null) rethrow;
            onFailure(error, stackTrace);
          } on FormatException catch (error, stackTrace) {
            if (onFailure == null) rethrow;
            onFailure(error, stackTrace);
          }
        }
        continue;
      }

      if (onFailure != null) {
        final error = DioException.badResponse(
          statusCode: response.statusCode ?? 0,
          requestOptions: response.requestOptions,
          response: response,
        );
        onFailure(error, StackTrace.current);
        if (response.statusCode == 401 ||
            response.statusCode == 403 ||
            response.statusCode == 429) {
          break;
        }
      } else if (response.statusCode != 404) {
        throw Exception(
          "Failed to get ${databaseConfiguration.tableName} with ids $idsString",
        );
      }
    }

    if (duplicates.isNotEmpty) {
      data.removeWhere((item) => duplicates.contains(idOf(item)));
    }
    if (data.length == 0) {
      return [];
    }

    Database database = await _getDatabase();

    try {
      String expirationDate = DateFormat(
        'yyyyMMdd',
      ).format(DateTime.now().add(Duration(days: 31)).toUtc());
      int version =
          databaseConfiguration.migrationConfig.migrationScripts.length;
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
    } finally {
      await database.close();
    }

    _data.addAll(data);

    return data;
  }

  Future<Database> _getDatabase({bool clearInvalid = false}) async {
    final database = await openDatabaseWithMigration(
      await databaseConfiguration.getPath(),
      databaseConfiguration.migrationConfig,
    );
    try {
      if (clearInvalid) {
        await _clearInvalidExpiredObjects(database: database);
      }
      return database;
    } catch (_) {
      await database.close();
      rethrow;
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
