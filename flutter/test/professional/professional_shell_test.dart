import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/professional_shell.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('shell retries database open, shows counts and persists history notes',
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
    // Seed a historical fixture only; no remote connection is simulated.
    await tester.runAsync(() async {
      await db.insert('sessions', {
        'id': 's1',
        'device_id': 'd1',
        'remote_id': '123',
        'started_at': '2026-01-01T10:00:00Z',
        'outcome': 'failed',
        'notes': 'Original note',
      });
    });
    await tester.tap(find.text('History'));
    await waitFor(find.text('Session history'));
    await waitFor(find.textContaining('Original note'));
    expect(find.text('PC A'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Updated note');
    await tester.tap(find.text('Save'));
    await waitFor(find.textContaining('Updated note'));
    final saved = await tester.runAsync(() => db.query('sessions',
        where: 'id = ?', whereArgs: ['s1']));
    expect(saved!.single['notes'], 'Updated note');
    await tester.tap(find.text('Dashboard'));
    await waitFor(find.widgetWithText(ListTile, 'Companies'));
    await tester.tap(find.text('History'));
    await waitFor(find.textContaining('Updated note'));
    expect(attempts, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
  });
}
