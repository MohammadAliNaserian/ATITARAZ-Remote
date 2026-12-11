import 'package:flutter_hbb/desktop/pages/professional_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Persian, Arabic and ASCII digits with relay routing', () {
    expect(professionalId('۱۲۳ ٤٥٦ 789/r'), '123456789/r');
  });
  test('Preserve the server and key in an explicit route', () {
    expect(professionalId('۱۲۳@host?key=A۹'), '123@host?key=A۹');
    expect(professionalId('pc۹.example'), 'pc۹.example');
  });
  test('Whitespace alone cannot start a session', () {
    expect(professionalId(' \t\n'), isEmpty);
  });
}
