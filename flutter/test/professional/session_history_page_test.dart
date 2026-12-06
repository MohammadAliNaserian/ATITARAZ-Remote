import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/session_history_page.dart';
import 'package:flutter_hbb/professional/session_history_store.dart';

class _HistoryStore implements ProfessionalSessionHistoryStore {
  final calls = <int>[];
  String? filter;
  bool fail = false;
  bool failSave = false;
  final savedNotes = <String, String>{};
  int saveCalls = 0;
  Completer<void>? pendingSave;

  @override
  Future<List<Map<String, Object?>>> list({
    String? deviceId,
    int limit = 100,
    int offset = 0,
  }) async {
    calls.add(offset);
    filter = deviceId;
    if (fail) throw StateError('Test load failure');
    if (deviceId != null) return [];
    return List.generate(offset == 0 ? 51 : 1, (i) => {
      'id': '${offset + i}',
      'device_name': 'Device ${offset + i}',
      'remote_id': '123',
      'outcome': 'failed',
      'started_at': '2026-01-01',
      'notes': savedNotes['${offset + i}'] ?? '',
    });
  }

  @override
  Future<bool> updateNotes(String sessionId, String notes) async {
    saveCalls++;
    await pendingSave?.future;
    if (failSave) throw StateError('Test save failure');
    savedNotes[sessionId] = notes;
    return true;
  }
}

Future<void> _mount(WidgetTester tester, _HistoryStore store) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ProfessionalSessionHistoryPage(store: store, persian: false),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pages forward and back without showing sentinel row',
      (tester) async {
    final store = _HistoryStore();
    await _mount(tester, store);
    expect(find.text('Device 0'), findsOneWidget);
    expect(find.text('Device 50'), findsNothing);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Device 50'), findsOneWidget);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Next'))
        .onPressed, isNull);
    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(store.calls, [0, 50, 0]);
  });

  testWidgets('filter resets offset and shows empty state', (tester) async {
    final store = _HistoryStore();
    await _mount(tester, store);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  missing  ');
    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    expect(store.filter, 'missing');
    expect(store.calls.last, 0);
    expect(find.text('No recorded sessions'), findsOneWidget);
  });

  testWidgets('failed load can be retried', (tester) async {
    final store = _HistoryStore()..fail = true;
    await _mount(tester, store);
    expect(find.text('Load failed; retry'), findsOneWidget);
    store.fail = false;
    await tester.tap(find.text('Load failed; retry'));
    await tester.pumpAndSettle();
    expect(find.text('Device 0'), findsOneWidget);
  });

  testWidgets('saving a note updates the displayed record', (tester) async {
    final store = _HistoryStore();
    await _mount(tester, store);
    await tester.tap(find.byTooltip('Edit note').first);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Follow up');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.savedNotes['0'], 'Follow up');
    expect(store.saveCalls, 1);
    expect(find.textContaining('Follow up'), findsOneWidget);
  });

  testWidgets('cancel does not write a note', (tester) async {
    final store = _HistoryStore();
    await _mount(tester, store);
    await tester.tap(find.byTooltip('Edit note').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.saveCalls, 0);
  });

  testWidgets('failed note save displays an error', (tester) async {
    final store = _HistoryStore()..failSave = true;
    await _mount(tester, store);
    await tester.tap(find.byTooltip('Edit note').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.saveCalls, 1);
    expect(store.savedNotes, isEmpty);
    expect(find.text('Could not save note'), findsOneWidget);
  });

  testWidgets('pending note save disables other edits and navigation',
      (tester) async {
    final store = _HistoryStore()..pendingSave = Completer<void>();
    await _mount(tester, store);
    await tester.tap(find.byTooltip('Edit note').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.saveCalls, 1);
    expect(tester.widget<IconButton>(find.ancestor(
        of: find.byTooltip('Edit note').first,
        matching: find.byType(IconButton),
      ).first)
        .onPressed, isNull);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Next'))
        .onPressed, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    store.pendingSave!.complete();
    await tester.pumpAndSettle();
    expect(store.saveCalls, 1);
    expect(tester.widget<IconButton>(find.ancestor(
        of: find.byTooltip('Edit note').first,
        matching: find.byType(IconButton),
      ).first)
        .onPressed, isNotNull);
  });
}
