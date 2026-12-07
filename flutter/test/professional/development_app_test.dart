import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/main.dart';

void main() {
  test('offline app defaults to Persian and system theme', () {
    const app = ProfessionalDevelopmentApp();
    expect(app.persian, isTrue);
    expect(app.themeMode, ThemeMode.system);
  });

  test('offline app accepts explicit language and theme preferences', () {
    const app = ProfessionalDevelopmentApp(
      persian: false,
      themeMode: ThemeMode.dark,
    );
    expect(app.persian, isFalse);
    expect(app.themeMode, ThemeMode.dark);
  });
}
