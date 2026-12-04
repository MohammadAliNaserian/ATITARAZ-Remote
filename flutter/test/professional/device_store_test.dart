import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/company_store.dart';
import 'package:flutter_hbb/professional/device_store.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late ProfessionalDeviceStore store;

  setUp(() async {
    sqfliteFfiInit();
    db = await ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath);
    final companies = ProfessionalCompanyStore(db);
    await companies.add('c1', 'Alpha');
    await companies.add('c2', 'شرکت نمونه');
    store = ProfessionalDeviceStore(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('device metadata, search, company and favorite filters', () async {
    await store.add('d1', 'c1', ' 123 ', ' Office PC ');
    await store.add('d2', 'c2', '123', 'سیستم');
    final first = (await store.list(search: 'OFFICE')).single;
    expect(first['remote_id'], '123');
    expect(first['name'], 'Office PC');
    expect(first.containsKey('credential_ref'), isFalse);
    expect((await store.list(search: 'نمونه')).single['id'], 'd2');
    expect((await store.list(search: '123')).length, 2);
    expect((await store.list(companyId: 'c1')).single['id'], 'd1');
    expect(await store.setFavorite('d2', true), isTrue);
    expect((await store.list(favoritesOnly: true)).single['id'], 'd2');
    expect(await store.list(companyId: 'c1', favoritesOnly: true), isEmpty);
    expect(await store.rename('d1', ' New name '), isTrue);
    expect((await store.list(search: 'new name')).single['id'], 'd1');
    expect(await store.rename('missing', 'Valid'), isFalse);
    expect(await store.setFavorite('missing', true), isFalse);
  });

  test('rejects invalid metadata, duplicates and unknown companies', () async {
    await expectLater(store.add(' ', 'c1', '123', 'PC'), throwsArgumentError);
    await expectLater(store.add('d1', 'c1', ' ', 'PC'), throwsArgumentError);
    await expectLater(store.add('d1', 'c1', '123', ' '), throwsArgumentError);
    await expectLater(store.add('d1', 'missing', '123', 'PC'),
        throwsA(isA<DatabaseException>()));
    await store.add('d1', 'c1', '123', 'PC');
    await expectLater(store.add('d2', 'c1', '123', 'Other'),
        throwsA(isA<DatabaseException>()));
    await expectLater(store.rename('d1', ' '), throwsArgumentError);
    expect((await store.list()).length, 1);
  });

  test('deletion preserves history and protects credential references', () async {
    await store.add('d1', 'c1', '123', 'PC');
    await store.add('d2', 'c1', '456', 'Protected');
    await db.update('devices', {'credential_ref': 'opaque-ref'},
        where: 'id = ?', whereArgs: ['d2']);
    await db.insert('sessions', {
      'id': 's1',
      'device_id': 'd1',
      'remote_id': '123',
      'started_at': '2026-01-01T00:00:00Z',
      'outcome': 'ended',
    });
    expect(await store.remove('d2'), isFalse);
    expect(await store.remove('d1'), isTrue);
    expect(await store.remove('missing'), isFalse);
    final session = (await db.query('sessions')).single;
    expect(session['device_id'], isNull);
    expect(session['remote_id'], '123');
    expect((await store.list()).single['id'], 'd2');
  });
}
