import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/dian_accent.dart';

void main() {
  testWidgets('Switch and restore DIAN accents without changing brightness',
      (t) async {
    DianAccent.restore('unknown');
    expect(DianAccent.orange, isFalse);
    addTearDown(() => DianAccent.restore('blue'));
    for (final fa in [true, false]) {
      await t.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
            body: StatefulBuilder(
                builder: (context, update) => DianPicker(
                    fa: fa,
                    onChanged: (warm) =>
                        update(() => DianAccent.orange = warm)))),
      ));
      await t.tap(find.byTooltip(fa ? 'تم نارنجی' : 'Orange theme'));
      await t.pumpAndSettle();
      expect(DianAccent.orange, isTrue);
      expect(Theme.of(t.element(find.byType(DianPicker))).brightness,
          Brightness.dark);
      await t.tap(find.byTooltip(fa ? 'تم آبی' : 'Blue theme'));
      await t.pumpAndSettle();
      expect(DianAccent.orange, isFalse);
    }
    DianAccent.restore('orange');
    expect(DianAccent.tone(1, 2), const Color(2));
  });
}
