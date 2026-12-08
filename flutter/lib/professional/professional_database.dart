import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Professional-only local storage. Credentials are stored externally.
class ProfessionalDatabase {
  static const schemaVersion = 2;

  static Future<Database> openForCurrentUser() async {
    sqfliteFfiInit();
    final directory = await getApplicationSupportDirectory();
    final folder = await directory.create(recursive: true);
    return open(databaseFactoryFfi,
        p.join(folder.path, 'dian-professional-v1.sqlite'));
  }

  static Future<Database> open(DatabaseFactory factory, String path) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          for (final statement in [..._migration001, _migration002]) {
            await db.execute(statement);
          }
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) await db.execute(_migration002);
        },
      ),
    );
  }

  static const _migration002 = '''CREATE TABLE preferences (
 id INTEGER PRIMARY KEY CHECK(id = 1),
 persian INTEGER NOT NULL CHECK(persian IN (0,1)),
 theme TEXT NOT NULL CHECK(theme IN ('system','light','dark'))
)''';

  // Mirrors professional/data/migrations/001_initial.sql.
  static const _migration001 = <String>[
    '''CREATE TABLE companies (
 id TEXT PRIMARY KEY NOT NULL,
 name TEXT NOT NULL CHECK(length(trim(name)) > 0),
 created_at TEXT NOT NULL
)''',
    '''CREATE TABLE devices (
 id TEXT PRIMARY KEY NOT NULL,
 company_id TEXT NOT NULL REFERENCES companies(id) ON DELETE RESTRICT,
 remote_id TEXT NOT NULL CHECK(length(trim(remote_id)) > 0),
 name TEXT NOT NULL CHECK(length(trim(name)) > 0),
 favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1)),
 credential_ref TEXT,
 UNIQUE(company_id, remote_id)
)''',
    '''CREATE TABLE sessions (
 id TEXT PRIMARY KEY NOT NULL,
 device_id TEXT REFERENCES devices(id) ON DELETE SET NULL,
 remote_id TEXT NOT NULL,
 started_at TEXT NOT NULL,
 ended_at TEXT,
 outcome TEXT NOT NULL CHECK(outcome IN ('connecting','connected','ended','failed','cancelled')),
 notes TEXT NOT NULL DEFAULT ''
)''',
    '''CREATE INDEX sessions_device_started ON sessions(device_id, started_at)''',
    '''CREATE INDEX devices_company ON devices(company_id)''',
  ];
}
