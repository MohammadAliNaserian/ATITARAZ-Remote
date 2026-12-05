import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/professional_shell.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('dashboard retries failed open and shows actual counts',
      (tester) async {
    sqfliteFfiInit();
    final db = (await tester.runAsync(() => ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath)))!;
    await tester.runAsync(() async {
      await db.rawInsert("INSERT INTO companies(id,name,created_at) VALUES ('c1','Company A','2026-01-01')");
      await db.rawInsert("INSERT INTO devices(id,company_id,remote_id,name,favorite) VALUES ('d1','c1','123','PC A',1),('d2','c1','456','PC B',0)");
    });
    var attempts = 0;
    Future<Database> open() async {
      attempts++;
      if (attempts == 1) {
        throw StateError('test open failure');
      }
      return db;
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 30));
        if (finder.evaluate().isNotEmpty &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          await tester.pumpAndSettle();
          return;
        }
      }
      fail('Expected widget did not appear: $finder');
    }

    await tester.pumpWidget(MaterialApp(
        home: ProfessionalShell(persian: false, openDatabase: open)));
    await waitFor(find.text('Load failed; retry'));
    expect(attempts, 1);
    await tester.tap(find.text('Load failed; retry'));
    await waitFor(find.widgetWithText(ListTile, 'Companies'));
    expect(attempts, 2);
    expect(find.widgetWithText(ListTile, '1'), findsNWidgets(2));
    expect(find.widgetWithText(ListTile, '2'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Devices'));
    await waitFor(find.text('PC A'));
    expect(find.text('PC B'), findsOneWidget);
    expect(attempts, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
  });
}
