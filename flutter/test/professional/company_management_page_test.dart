import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/company_management_page.dart';
import 'package:flutter_hbb/professional/company_store.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('company page adds, renames, searches and deletes',
      (tester) async {
    sqfliteFfiInit();
    final db = await tester.runAsync(() => ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath));
    final store = ProfessionalCompanyStore(db!);
    addTearDown(() => db.close());

    Future<void> settleDatabase() async {
      // FFI uses a real isolate, outside the widget test fake clock.
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 30));
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
            find.byType(LinearProgressIndicator).evaluate().isEmpty) {
          await tester.pumpAndSettle();
          return;
        }
      }
      fail('Database operation did not settle');
    }

    await tester.pumpWidget(MaterialApp(
      home: ProfessionalCompanyManagementPage(
        store: store,
        newId: () => 'company-1',
      ),
    ));
    await settleDatabase();
    expect(find.text('No companies'), findsOneWidget);

    await tester.tap(find.byTooltip('Add company'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'آتی تراز');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await settleDatabase();
    expect(find.text('آتی تراز'), findsOneWidget);

    await tester.tap(find.byTooltip('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Renamed');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await settleDatabase();
    expect(find.text('Renamed'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pump();
    await settleDatabase();
    expect(find.text('No companies'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await settleDatabase();

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await settleDatabase();
    expect(find.text('No companies'), findsOneWidget);
    final rows = await tester.runAsync(() => store.list());
    expect(rows, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
