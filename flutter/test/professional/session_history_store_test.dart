import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_hbb/professional/session_history_store.dart';

void main() {
  late Database db;
  late ProfessionalSessionHistoryStore store;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('CREATE TABLE devices (id TEXT PRIMARY KEY, name TEXT)');
    await db.execute('CREATE TABLE sessions (id TEXT PRIMARY KEY, device_id TEXT, remote_id TEXT, started_at TEXT, ended_at TEXT, outcome TEXT, notes TEXT)');
    await db.insert('devices', {'id': 'd1', 'name': 'Office'});
    for (final id in ['a', 'b', 'c']) {
      await db.insert('sessions', {
        'id': id,
        'device_id': id == 'c' ? 'missing' : 'd1',
        'remote_id': '123',
        'started_at': '2026-01-01T00:00:00Z',
        'outcome': 'failed',
        'notes': '',
      });
    }
    store = ProfessionalSessionHistoryStore(db);
  });
  tearDown(() async => db.close());

  test('orders ties deterministically and retains missing devices', () async {
    final rows = await store.list();
    expect(rows.map((r) => r['id']), ['c', 'b', 'a']);
    expect(rows.first['device_name'], isNull);
    expect(rows.last['device_name'], 'Office');
  });

  test('filters and paginates without duplicating records', () async {
    final rows = await store.list(deviceId: 'd1', limit: 1, offset: 1);
    expect(rows.single['id'], 'a');
    expect(await store.list(deviceId: "' OR 1=1 --"), isEmpty);
  });

  test('rejects invalid pagination', () async {
    await expectLater(store.list(limit: 0), throwsArgumentError);
    await expectLater(store.list(limit: 501), throwsArgumentError);
    await expectLater(store.list(offset: -1), throwsArgumentError);
  });

  test('updates only the selected note and reports missing records', () async {
    expect(await store.updateNotes('a', 'Checked'), isTrue);
    expect(await store.updateNotes('unknown', 'No'), isFalse);
    await expectLater(store.updateNotes(' ', 'No'), throwsArgumentError);
    final rows = await store.list();
    expect(rows.last['notes'], 'Checked');
    expect(rows.first['notes'], '');
    expect(rows.last['outcome'], 'failed');
  });
}
