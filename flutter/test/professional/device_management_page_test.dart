import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/company_store.dart';
import 'package:flutter_hbb/professional/device_store.dart';
import 'package:flutter_hbb/professional/device_management_page.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('device page adds, searches, renames, favorites and removes',
      (tester) async {
    sqfliteFfiInit();
    final db = (await tester.runAsync(() => ProfessionalDatabase.open(
        databaseFactoryFfi, inMemoryDatabasePath)))!;
    addTearDown(() => db.close());
    final companies = ProfessionalCompanyStore(db);
    final store = ProfessionalDeviceStore(db);
    await tester.runAsync(() => companies.add('c1', 'Company A'));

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

    Widget page({bool favorites = false}) => MaterialApp(
          home: Scaffold(
            body: ProfessionalDeviceManagementPage(
              key: ValueKey(favorites),
              store: store,
              companies: companies,
              newId: () => 'd1',
              persian: false,
              favoritesOnly: favorites,
            ),
          ),
        );

    await tester.pumpWidget(page());
    await waitFor(find.text('No devices found.'));
    await tester.tap(find.text('New device'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '123456');
    await tester.enterText(find.byType(TextFormField).at(1), 'Office PC');
    await tester.tap(find.text('Save'));
    await waitFor(find.text('Office PC'));

    await tester.enterText(find.byType(TextField), 'missing');
    await waitFor(find.text('No devices found.'));
    await tester.enterText(find.byType(TextField), '123456');
    await waitFor(find.text('Office PC'));
    await tester.enterText(find.byType(TextField), '');
    await waitFor(find.text('Office PC'));

    await tester.tap(find.byTooltip('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Renamed PC');
    await tester.tap(find.text('Save'));
    await waitFor(find.text('Renamed PC'));
    await tester.tap(find.byTooltip('Favorite'));
    await waitFor(find.byIcon(Icons.star));

    await tester.pumpWidget(page(favorites: true));
    await waitFor(find.text('Renamed PC'));
    expect(find.text('New device'), findsNothing);
    await tester.tap(find.byTooltip('Favorite'));
    await waitFor(find.text('No devices found.'));

    await tester.pumpWidget(page());
    await waitFor(find.text('Renamed PC'));
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Renamed PC'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Remove'));
    await waitFor(find.text('No devices found.'));
    final rows = await tester.runAsync(() => store.list());
    expect(rows, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
