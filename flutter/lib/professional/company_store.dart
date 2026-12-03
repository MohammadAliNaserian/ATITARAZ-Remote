import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Company operations for the local Professional workspace.
class ProfessionalCompanyStore {
  ProfessionalCompanyStore(this._db);
  final Database _db;

  Future<void> add(String id, String name) async {
    if (id.trim().isEmpty || name.trim().isEmpty) {
      throw ArgumentError('Company ID and name are required');
    }
    await _db.insert('companies', {
      'id': id,
      'name': name.trim(),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> list({String search = ''}) async {
    final rows = await _db.query('companies', orderBy: 'name COLLATE NOCASE, id');
    final term = search.trim().toLowerCase();
    return rows.where((row) =>
        (row['name'] as String).toLowerCase().contains(term)).toList();
  }

  Future<bool> rename(String id, String name) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Company name is required');
    }
    return await _db.update('companies', {'name': name.trim()},
        where: 'id = ?', whereArgs: [id]) == 1;
  }

  /// SQLite rejects deletion while devices reference the company.
  Future<bool> remove(String id) async {
    return await _db.delete('companies', where: 'id = ?', whereArgs: [id]) == 1;
  }
}
