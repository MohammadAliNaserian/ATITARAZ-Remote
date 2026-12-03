import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/company_store.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('company CRUD, search and restricted deletion', () async {
    sqfliteFfiInit();
    final db = await ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath);
    try {
      final store = ProfessionalCompanyStore(db);
      await store.add('c1', ' Alpha ');
      await store.add('c2', 'شرکت نمونه');
      expect((await store.list(search: 'ALPHA')).single['name'], 'Alpha');
      expect(await store.rename('c1', 'Beta'), isTrue);
      expect(await store.rename('missing', 'Beta'), isFalse);
      expect((await store.list(search: 'نمونه')).single['id'], 'c2');
      await expectLater(store.add('c3', ' '), throwsArgumentError);
      await db.insert('devices', {
        'id': 'd1',
        'company_id': 'c1',
        'remote_id': '123',
        'name': 'Device',
      });
      await expectLater(store.remove('c1'), throwsA(isA<DatabaseException>()));
      expect(await store.remove('c2'), isTrue);
      expect(await store.remove('missing'), isFalse);
      expect((await store.list()).single['name'], 'Beta');
    } finally {
      await db.close();
    }
  });
}
