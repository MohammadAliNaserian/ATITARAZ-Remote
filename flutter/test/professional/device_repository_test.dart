import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/device_repository.dart';

void main() {
  test('device round trips schema fields and trims display values', () {
    final device = Device(
      id: 'd1',
      companyId: 'c1',
      remoteId: ' 123 ',
      name: ' PC ',
      favorite: true,
      credentialRef: 'opaque-ref',
    );
    final row = device.toRow();
    expect(row['favorite'], 1);
    expect(row.containsKey('password'), isFalse);
    final restored = Device.fromRow(row);
    expect(restored.id, 'd1');
    expect(restored.companyId, 'c1');
    expect(restored.remoteId, '123');
    expect(restored.name, 'PC');
    expect(restored.favorite, isTrue);
    expect(restored.credentialRef, 'opaque-ref');
  });

  test('device rejects blank required fields', () {
    for (var i = 0; i < 4; i++) {
      final values = ['d1', 'c1', '123', 'PC'];
      values[i] = ' ';
      expect(
        () => Device(
          id: values[0],
          companyId: values[1],
          remoteId: values[2],
          name: values[3],
        ),
        throwsArgumentError,
      );
    }
  });
}
