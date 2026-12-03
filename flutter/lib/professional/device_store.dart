import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Local device metadata only. Never accepts or stores passwords.
class ProfessionalDeviceStore {
  ProfessionalDeviceStore(this._db);
  final Database _db;

  Map<String, Object?> _metadata(String companyId, String remoteId, String name) {
    if (companyId.trim().isEmpty || remoteId.trim().isEmpty || name.trim().isEmpty) {
      throw ArgumentError('Company, remote ID and name are required');
    }
    return {
      'company_id': companyId,
      'remote_id': remoteId.trim(),
      'name': name.trim(),
    };
  }

  Future<void> add(String id, String companyId, String remoteId, String name) async {
    if (id.trim().isEmpty) throw ArgumentError('Device ID is required');
    await _db.insert('devices', {
      'id': id,
      ..._metadata(companyId, remoteId, name),
    });
  }

  Future<List<Map<String, Object?>>> list({String? companyId, String search = '', bool favoritesOnly = false}) async {
    final rows = await _db.rawQuery(
      'SELECT d.id, d.company_id, d.remote_id, d.name, d.favorite, '
      'c.name AS company_name FROM devices d JOIN companies c ON c.id = d.company_id '
      'WHERE (? IS NULL OR d.company_id = ?) AND (? = 0 OR d.favorite = 1) '
      'ORDER BY c.name COLLATE NOCASE, d.name COLLATE NOCASE, d.id',
      [companyId, companyId, favoritesOnly ? 1 : 0],
    );
    final term = search.trim().toLowerCase();
    return rows.where((row) => ['name', 'remote_id', 'company_name'].any(
      (key) => (row[key] as String).toLowerCase().contains(term),
    )).toList();
  }

  Future<bool> rename(String id, String name) async {
    if (name.trim().isEmpty) throw ArgumentError('Device name is required');
    return await _db.update('devices', {'name': name.trim()},
        where: 'id = ?', whereArgs: [id]) == 1;
  }

  Future<bool> setFavorite(String id, bool favorite) async {
    return await _db.update('devices', {'favorite': favorite ? 1 : 0},
        where: 'id = ?', whereArgs: [id]) == 1;
  }

  /// Session history is retained by the database's ON DELETE SET NULL rule.
  /// Credential cleanup must be coordinated by the future credential service.
  Future<bool> remove(String id) async {
    return await _db.delete('devices',
        where: 'id = ? AND credential_ref IS NULL', whereArgs: [id]) == 1;
  }
}
