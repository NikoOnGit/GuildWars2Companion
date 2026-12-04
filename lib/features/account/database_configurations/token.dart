// @dart=2.12

import 'package:guildwars2_companion/core/services/database_migration.dart';

class TokenConfiguration {
  static final List<String> _initializationScripts = [
    '''
      CREATE TABLE tokens(
        id INTEGER PRIMARY KEY,
        name TEXT,
        token TEXT,
        date TEXT
      )
    '''
  ];

  static final List<String> _migrationScripts = [

  ];

  static final MigrationConfig config = MigrationConfig(
    initializationScript: _initializationScripts,
    migrationScripts: _migrationScripts,
  );
}