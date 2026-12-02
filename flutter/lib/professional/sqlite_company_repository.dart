import 'package:sqflite/sqflite.dart';
import 'company_repository.dart';

class SqliteCompanyRepository implements CompanyRepository {
  SqliteCompanyRepository(this.db);
  final Database db;

  @override
  Future<List<Company>> list() async {
    final rows = await db.query('companies', orderBy: 'name COLLATE NOCASE, id');
    return rows.map(Company.fromRow).toList(growable: false);
  }

  @override
  Future<void> insert(Company company) async {
    await db.insert('companies', company.toRow(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> rename(String id, String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) throw ArgumentError('Company name is empty.');
    final count = await db.update('companies', {'name': normalized},
        where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Company not found.');
  }

  @override
  Future<void> delete(String id) async {
    // Database owner must enable foreign_keys on every connection.
    final count = await db.delete('companies', where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Company not found.');
  }
}
