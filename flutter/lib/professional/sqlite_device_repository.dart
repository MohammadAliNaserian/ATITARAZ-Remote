import 'package:sqflite/sqflite.dart';
import 'device_repository.dart';

class SqliteDeviceRepository implements DeviceRepository {
  SqliteDeviceRepository(this.db);
  final Database db;

  @override
  Future<List<Device>> listForCompany(String companyId) async {
    final rows = await db.query('devices',
        where: 'company_id = ?',
        whereArgs: [companyId],
        orderBy: 'name COLLATE NOCASE, id');
    return rows.map(Device.fromRow).toList(growable: false);
  }

  @override
  Future<void> insert(Device device) async {
    await db.insert('devices', device.toRow(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> rename(String id, String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) throw ArgumentError('Device name is empty.');
    await _update(id, {'name': normalized});
  }

  @override
  Future<void> setFavorite(String id, bool favorite) async {
    await _update(id, {'favorite': favorite ? 1 : 0});
  }

  Future<void> _update(String id, Map<String, Object?> values) async {
    final count = await db.update('devices', values,
        where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Device not found.');
  }

  @override
  Future<void> delete(String id) async {
    // Database owner must enable foreign_keys on every connection.
    final count = await db.delete('devices', where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Device not found.');
  }
}
