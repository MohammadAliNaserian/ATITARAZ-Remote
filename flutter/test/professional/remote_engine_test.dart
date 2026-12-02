import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/remote_engine.dart';

void main() {
  test('unvalidated engine never reports online', () async {
    expect(await const DisconnectedRemoteEngine().presence('123'), RemotePresence.unknown);
  });
  test('unvalidated engine rejects connection', () async {
    await expectLater(const DisconnectedRemoteEngine().connect('123'), throwsStateError);
  });
}
