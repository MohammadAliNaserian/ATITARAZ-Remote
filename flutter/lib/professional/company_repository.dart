class Company {
  Company({required this.id, required String name, required this.createdAt})
      : name = name.trim() {
    if (id.trim().isEmpty || this.name.isEmpty) {
      throw ArgumentError('Company ID and name must not be empty.');
    }
  }

  final String id;
  final String name;
  final DateTime createdAt;

  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  factory Company.fromRow(Map<String, Object?> row) => Company(
        id: row['id'] as String,
        name: row['name'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
}

abstract class CompanyRepository {
  Future<List<Company>> list();
  Future<void> insert(Company company);
  Future<void> rename(String id, String name);
  Future<void> delete(String id);
}
