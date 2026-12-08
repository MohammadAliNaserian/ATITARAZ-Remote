import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/professional_shell.dart';

void main() {
  testWidgets('settings switch language and apply theme selection',
      (tester) async {
    var persian = true;
    var mode = ThemeMode.system;
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, update) => MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: mode,
        home: ProfessionalShell(
          persian: persian,
          themeMode: mode,
          openDatabase: () async => throw StateError('Offline test database'),
          onLanguageChanged: (value) => update(() => persian = value),
          onThemeChanged: (value) => update(() => mode = value),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تنظیمات'));
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SwitchListTile))),
        TextDirection.rtl);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Persian language'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SwitchListTile))),
        TextDirection.ltr);
    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(mode, ThemeMode.dark);
    expect(Theme.of(tester.element(find.byType(SwitchListTile))).brightness,
        Brightness.dark);
    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light').last);
    await tester.pumpAndSettle();
    expect(mode, ThemeMode.light);
    expect(Theme.of(tester.element(find.byType(SwitchListTile))).brightness,
        Brightness.light);
  });
}
