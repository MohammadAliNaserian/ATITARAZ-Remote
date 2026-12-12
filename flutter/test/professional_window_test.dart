import 'dart:ui';
import 'package:flutter_hbb/desktop/professional_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Professional builds use the desktop window policy', () {
    expect(
        professionalWindow,
        const bool.fromEnvironment('DIAN_PROFESSIONAL') &&
            !const bool.fromEnvironment('DIAN_QUICK_SUPPORT'));
  });
  test('First launch and inherited Quick Support size', () {
    expect(needsProfessionalFrame(null, null, false), isTrue);
    for (final dpi in [1.0, 1.25, 1.5, 2.0]) {
      expect(needsProfessionalFrame(400 * dpi, 700 * dpi, false), isTrue);
    }
  });
  test('Preserve user sizing and maximized state', () {
    expect(needsProfessionalFrame(1160, 720, false), isFalse);
    expect(needsProfessionalFrame(null, null, true), isFalse);
  });
  test('Fit the usable desktop at display scale', () {
    expect(professionalFrame(const Size(1920, 1040), 1), const Size(1280, 853));
    expect(
        professionalFrame(const Size(1920, 1050), 1.5), const Size(1280, 700));
    expect(professionalFrame(const Size(1600, 1200), 2), const Size(800, 600));
  });
}
