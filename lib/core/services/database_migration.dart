import 'package:sqflite/sqflite.dart';

class MigrationConfig {
  final List<String> initializationScript;
  final List<String> migrationScripts;

  MigrationConfig({this.initializationScript, this.migrationScripts})
      : assert(initializationScript != null),
        assert(migrationScripts != null);

  int get version => migrationScripts.length + 1;

  Future<void> create(Database database, int version) async {
    for (final script in initializationScript) {
      await database.execute(script);
    }
    for (final script in migrationScripts) {
      await database.execute(script);
    }
  }

  Future<void> upgrade(
      Database database, int oldVersion, int newVersion) async {
    if (oldVersion < 1 || oldVersion >= newVersion || newVersion != version) {
      throw StateError(
          'Invalid database migration: $oldVersion to $newVersion');
    }
    for (var index = oldVersion - 1; index < newVersion - 1; index++) {
      await database.execute(migrationScripts[index]);
    }
  }
}

Future<Database> openDatabaseWithMigration(
    String path, MigrationConfig config) {
  return openDatabase(
    path,
    version: config.version,
    onCreate: config.create,
    onUpgrade: config.upgrade,
  );
}
