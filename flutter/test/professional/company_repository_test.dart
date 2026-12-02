import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/company_repository.dart';

void main() {
  test('company trims name and round trips UTC timestamp', () {
    final company = Company(id: 'c1', name: '  Test  ',
        createdAt: DateTime.parse('2026-12-02T12:00:00+03:30'));
    final restored = Company.fromRow(company.toRow());
    expect(restored.id, 'c1');
    expect(restored.name, 'Test');
    expect(restored.createdAt, DateTime.utc(2026, 12, 2, 8, 30));
  });
  test('company rejects blank name and ID', () {
    expect(() => Company(id: 'c1', name: ' ', createdAt: DateTime.utc(2026)),
        throwsArgumentError);
    expect(() => Company(id: ' ', name: 'Test', createdAt: DateTime.utc(2026)),
        throwsArgumentError);
  });
}
