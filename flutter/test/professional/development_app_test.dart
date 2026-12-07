import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/main.dart';
import 'package:flutter_hbb/professional/professional_shell.dart';

void main() {
  test('offline app defaults to Persian and system theme', () {
    const app = ProfessionalDevelopmentApp();
    expect(app.persian, isTrue);
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets('offline app configures both themes and forwards language',
      (tester) async {
    // Inspect the root configuration without mounting the database-backed shell.
    late MaterialApp config;
    await tester.pumpWidget(Builder(builder: (context) {
      config = const ProfessionalDevelopmentApp(
        persian: false,
        themeMode: ThemeMode.dark,
      ).build(context) as MaterialApp;
      return const SizedBox.shrink();
    }));
    expect(config.title, 'DIAN EasyDesk Professional');
    expect(config.debugShowCheckedModeBanner, isFalse);
    expect(config.themeMode, ThemeMode.dark);
    expect(config.theme!.brightness, Brightness.light);
    expect(config.darkTheme!.brightness, Brightness.dark);
    expect((config.home! as ProfessionalShell).persian, isFalse);
  });
}
