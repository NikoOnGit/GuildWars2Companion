import 'dart:convert';
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

class RealHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext context) =>
      super.createHttpClient(context);
}

class TestPathProvider extends PathProviderPlatform {
  TestPathProvider(this.directory);

  final String directory;

  @override
  Future<String> getTemporaryPath() async => directory;

  @override
  Future<String> getApplicationSupportPath() async => directory;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ffi.sqfliteFfiInit();
  sqflite.databaseFactory = ffi.databaseFactoryFfi;

  final imageBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8'
    '/x8AAwMCAO+/aX8AAAAASUVORK5CYII=',
  );
  Directory directory;
  String databasePath;
  CacheManager manager;
  HttpServer server;
  int requests;
  PathProviderPlatform originalPathProvider;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gw2_image_cache_test_');
    databasePath = path.join(directory.path, 'libCachedImageData.db');
    await sqflite.databaseFactory.setDatabasesPath(directory.path);
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = TestPathProvider(directory.path);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    requests = 0;
    server.listen((request) async {
      requests++;
      request.response.headers.contentType = ContentType('image', 'png');
      request.response.headers.set('cache-control', 'public, max-age=3600');
      request.response.add(imageBytes);
      await request.response.close();
    });
  });

  tearDown(() async {
    if (manager != null) {
      await manager.dispose();
      manager = null;
    }
    await server.close(force: true);
    PathProviderPlatform.instance = originalPathProvider;
    await directory.delete(recursive: true);
  });

  CacheManager openManager() => CacheManager(Config(
        DefaultCacheManager.key,
        repo: CacheObjectProvider(path: databasePath),
      ));

  test('downloads an image and reuses it from disk after reopening', () async {
    final url = 'http://${server.address.address}:${server.port}/image.png';
    final overrides = RealHttpOverrides();
    final downloaded = await HttpOverrides.runZoned(
      () {
        manager = openManager();
        return manager.getSingleFile(url);
      },
      createHttpClient: overrides.createHttpClient,
    );

    expect(await downloaded.readAsBytes(), imageBytes);
    expect(requests, 1);
    await manager.dispose();
    manager = openManager();

    final cached = await manager.getSingleFile(url);
    expect(await cached.readAsBytes(), imageBytes);
    expect(requests, 1);
  });

  test('reads a representative cache from the previous manager', () async {
    final url = 'http://${server.address.address}:${server.port}/legacy.png';
    final cacheDirectory =
        Directory(path.join(directory.path, DefaultCacheManager.key));
    await cacheDirectory.create();
    await File(path.join(cacheDirectory.path, 'legacy.png'))
        .writeAsBytes(imageBytes);

    final database = await sqflite.openDatabase(
      databasePath,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cacheObject (
            _id INTEGER PRIMARY KEY, url TEXT, key TEXT, relativePath TEXT,
            eTag TEXT, validTill INTEGER, touched INTEGER, length INTEGER
          )
        ''');
        await db.execute(
          'CREATE UNIQUE INDEX cacheObjectkey ON cacheObject (key)',
        );
      },
    );
    await database.insert('cacheObject', {
      'url': url,
      'key': url,
      'relativePath': 'legacy.png',
      'eTag': null,
      'validTill':
          DateTime.now().add(Duration(hours: 1)).millisecondsSinceEpoch,
      'touched': DateTime.now().millisecondsSinceEpoch,
      'length': imageBytes.length,
    });
    await database.close();

    manager = openManager();
    expect(await manager.getFileFromCache(url), isNotNull);
    final cached = await manager.getSingleFile(url);
    expect(await cached.readAsBytes(), imageBytes);
    expect(requests, 0);
  });
}
