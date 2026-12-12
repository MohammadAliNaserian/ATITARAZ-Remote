import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/widgets/dian_brand.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final fa in [true, false]) {
    for (final width in [1068.0, 720.0]) {
      testWidgets('Dashboard layout fa=$fa width=$width', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width == 720 ? 500 : 768);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
            home: Directionality(
                textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                child: ProfessionalDashboard(
                    fa: fa,
                    warning: const SizedBox.shrink(),
                    destination: const SizedBox.expand(key: Key('remote')),
                    identity: const SizedBox.expand(key: Key('local')),
                    recent: const SizedBox.expand(key: Key('recent')),
                    quick: const SizedBox.expand(key: Key('quick'))))));
        Rect rect(String name) => tester.getRect(find.byKey(Key(name)));
        expect(tester.takeException(), isNull);
        expect(find.text('DIAN EasyDesk'), findsOneWidget);
        expect(rect('remote').left > rect('local').left, fa);
        expect(rect('quick').left > rect('recent').left, fa);
        final scale = width < 810 ? width / 810 : 1.0;
        expect(rect('recent').top - rect('remote').bottom, closeTo(14 * scale, .01));
        expect(rect('remote').top, closeTo(122 * scale, .01));
        for (final name in ['local', 'remote', 'recent', 'quick']) {
          expect(rect(name).left, greaterThanOrEqualTo(0));
          expect(rect(name).right, lessThanOrEqualTo(width));
        }
        if (width == 1068) {
          expect(rect('local').width, closeTo(400, 1));
          expect(rect('quick').width, 342);
        } else {
          await tester.drag(
              find.byType(ProfessionalDashboard), const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(rect('recent').bottom, lessThanOrEqualTo(500));
        }
      });
    }
  }
}
