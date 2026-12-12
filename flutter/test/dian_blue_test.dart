import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/dian_blue.dart';

void main() {
  testWidgets('Quick Support header opens server selection once',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var opened = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Directionality(
      textDirection: TextDirection.rtl,
      child: DianBanner('DIAN EasyDesk', chooseServer: () => opened++),
    ))));
    await tester.tapAt(const Offset(40, 35));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Support receipt keeps the server reference selectable',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        titlePadding: EdgeInsets.zero,
        title: const DianBanner('درخواست ریموت'),
        content:
            dianResult(Icons.check, Colors.green, 'درخواست ثبت شد', 'QS-123'),
      ),
    )));
    expect(find.text('QS-123'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
