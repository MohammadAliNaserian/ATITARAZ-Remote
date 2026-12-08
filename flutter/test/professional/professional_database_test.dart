import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('initializes schema and enforces foreign keys', () async {
    sqfliteFfiInit();
    final db = await ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath);
    try {
      expect(await db.getVersion(), 2);
      final tables = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table'");
      expect(tables.map((row) => row['name']),
          containsAll(['companies', 'devices', 'sessions', 'preferences']));
      final pragma = await db.rawQuery('PRAGMA foreign_keys');
      expect(pragma.single.values.single, 1);
      await expectLater(
        db.insert('devices', {
          'id': 'd1',
          'company_id': 'missing',
          'remote_id': '123',
          'name': 'Test device',
        }),
        throwsA(isA<DatabaseException>()),
      );
    } finally {
      await db.close();
    }
  });
}
