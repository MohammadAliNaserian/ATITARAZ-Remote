import 'package:flutter_hbb/desktop/widgets/dian_accent.dart';
import "dart:io";
import "dart:ui" as ui;
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_hbb/desktop/widgets/blue_home.dart";
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/dian_blue.dart';

void main() {
  setUpAll(() async {
    DianAccent.restore(const String.fromEnvironment('TEST_DIAN_ACCENT'));
    for (final name in ['Vazirmatn', 'Roboto', 'Ahem', 'MaterialIcons']) {
      final loader = FontLoader(name)
        ..addFont(rootBundle.load(name == 'MaterialIcons'
            ? 'fonts/MaterialIcons-Regular.otf'
            : 'assets/Vazirmatn.ttf'));
      await loader.load();
    }
  });
  for (final fa in [true, false]) {
    for (final dark in [true, false]) {
      for (final scale in [1.0, 1.25, 1.5]) {
        testWidgets('Blue home fa=$fa dark=$dark scale=$scale', (t) async {
          await t.binding.setSurfaceSize(const Size(384, 660));
          addTearDown(() => t.binding.setSurfaceSize(null));
          final id = TextEditingController(text: '794 321 560');
          final pass = TextEditingController(text: '••••••');
          addTearDown(id.dispose);
          addTearDown(pass.dispose);
          final key = GlobalKey();
          void noop() {}
          await t.pumpWidget(MaterialApp(
              theme: ThemeData(
                  fontFamily: 'Vazirmatn',
                  brightness: dark ? Brightness.dark : Brightness.light),
              home: Scaffold(
                  body: MediaQuery(
                      data:
                          MediaQueryData(textScaler: TextScaler.linear(scale)),
                      child: Directionality(
                          textDirection:
                              fa ? TextDirection.rtl : TextDirection.ltr,
                          child: RepaintBoundary(
                              key: key,
                              child: BlueHome(
                                  fa: fa,
                                  dark: dark,
                                  status: Text(fa ? 'آماده اتصال' : 'Ready'),
                                  warning: const SizedBox.shrink(),
                                  id: id,
                                  password: pass,
                                  choose: noop,
                                  test: noop,
                                  copyId: noop,
                                  copyAll: noop,
                                  request: noop,
                                  language: noop,
                                  theme: noop,
                                  changeAccent: (_) {},
                                  refresh: noop,
                                  permanent: noop)))))));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(t.getCenter(find.text('FA / EN')).dx, greaterThan(250));
          if (scale == 1) {
            expect(
                t
                    .getBottomLeft(find.text(
                        fa ? 'تنظیم رمز عبور ثابت' : 'Set permanent password'))
                    .dy,
                lessThan(570));
            final boundary =
                key.currentContext!.findRenderObject() as RenderRepaintBoundary;
            await t.runAsync(() async {
              final frame = await boundary.toImage();
              final bytes =
                  await frame.toByteData(format: ui.ImageByteFormat.png);
              await File('${Directory.systemTemp.path}/blue-$fa-$dark.png')
                  .writeAsBytes(bytes!.buffer.asUint8List());
              frame.dispose();
            });
          }
        });
      }
    }
  }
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
