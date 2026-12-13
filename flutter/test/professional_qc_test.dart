import 'package:flutter_hbb/desktop/widgets/dian_accent.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/desktop/pages/professional_home.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/professional_window.dart';
import 'package:flutter_hbb/desktop/widgets/professional_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Binding extends Fake implements RustdeskImpl {
  String lang = 'fa';
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name == 'Ready' ? 'آماده اتصال' : name;
  @override
  String mainGetBuildinOption({required String key, dynamic hint}) => '';
  @override
  String mainGetLocalOption({required String key, dynamic hint}) =>
      key == kCommConfKeyLang
          ? lang
          : key == kCommConfKeyTheme
              ? 'light'
              : '';
  @override
  String getLocalFlutterOption({required String k, dynamic hint}) => '';
  @override
  bool isDisableAb({dynamic hint}) => false;
  @override
  bool isDisableAccount({dynamic hint}) => false;
  @override
  bool isDisableGroupPanel({dynamic hint}) => false;
  @override
  bool isDisableSettings({dynamic hint}) => false;
  @override
  bool isIncomingOnly({dynamic hint}) => false;
  @override
  bool mainIsOptionFixed({required String key, dynamic hint}) => false;
  @override
  Future<bool> isPresetPassword({dynamic hint}) async => false;
  @override
  Future<bool> mainIsUsingPublicServer({dynamic hint}) async => false;
  @override
  Future<String> mainGetConnectStatus({dynamic hint}) async =>
      '{"status_num":1,"video_conn_count":0}';
  @override
  Future<String> mainGetVersion({dynamic hint}) async => '1.5.3';
  @override
  Future<String> mainGetOption({required String key, dynamic hint}) async =>
      'rd.lopen.ir';
  @override
  Future<void> mainLoadRecentPeers({dynamic hint}) async {}
  @override
  Future<String> mainGetLicense({dynamic hint}) async => 'AGPL-3.0';
  @override
  Future<String> mainGetBuildDate({dynamic hint}) async => 'Test build';
  @override
  Future<String> mainGetFingerprint({dynamic hint}) async => '';
  @override
  Future<String> mainGetMyId({dynamic hint}) async => '';
}

void main() {
  final b = _Binding();
  final stopped = false.obs;
  setUpAll(() async {
    DianAccent.restore(const String.fromEnvironment('TEST_DIAN_ACCENT'));
    isTest = true;
    platformFFI.setBindingForTesting(b);
    await initGlobalFFI();
    Get.put<RxBool>(stopped, tag: 'stop-service');
    gFFI.serverModel.serverId.text = '794 321 560';
    gFFI.serverModel.serverPasswd.text = 'testPW';
    gFFI.recentPeersModel.peers = [
      for (var i = 0; i < 3; i++)
        Peer.fromJson({
          'id': ['482765309', '315908447', '671204883'][i],
          'alias': ['سیستم حسابداری', 'سرور شرکت', 'سیستم مدیریت'][i],
          'platform': 'Windows',
          if (i == 0)
            'dian-last-session-ms':
                DateTime(2024, 3, 5, 12).millisecondsSinceEpoch.toString(),
        })
    ];
    if (Platform.isWindows) {
      final fonts = '${Platform.environment["SystemRoot"]}/Fonts';
      final segoe = FontLoader('Segoe UI');
      for (final name in ['segoeui.ttf', 'segoeuib.ttf']) {
        segoe.addFont(File('$fonts/$name')
            .readAsBytes()
            .then((bytes) => ByteData.sublistView(bytes)));
      }
      await segoe.load();
    }
    for (final entry in {
      'Vazirmatn': 'assets/Vazirmatn.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      if (!Platform.isWindows) 'Segoe UI': 'assets/Vazirmatn.ttf',
      'Roboto': 'assets/Vazirmatn.ttf',
      'Ahem': 'assets/Vazirmatn.ttf'
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
  });
  if (professionalWindow) {
    for (final fa in [true, false]) {
      for (final dark in [true, false]) {
        testWidgets('Professional About fa=$fa dark=$dark', (t) async {
          b.lang = fa ? 'fa' : 'en';
          final theme = professionalTheme(
              dark ? MyTheme.darkTheme : MyTheme.lightTheme,
              persian: fa);
          expect(theme.textTheme.bodyMedium!.fontFamily,
              fa ? 'Vazirmatn' : 'Segoe UI');
          final boundary = GlobalKey();
          await t.pumpWidget(MaterialApp(
              theme: theme,
              home: Directionality(
                  textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                  child: RepaintBoundary(
                      key: boundary,
                      child: const Scaffold(
                          body: ProfessionalSection(
                              title: dianProduct,
                              icon: Icons.info_outline,
                              inset: false,
                              child: DesktopAboutPage()))))));
          await t.pumpAndSettle();
          expect(find.textContaining('AGPL-3.0'), findsOneWidget);
          expect(find.text('ATITARAZ'), findsNothing);
          expect(find.textContaining('RustDesk ·'), findsNothing);
          expect(find.textContaining('Purslane Tech'), findsOneWidget);
          for (final label in [
            fa ? 'بیانیه حریم خصوصی' : 'Privacy Statement',
            fa ? 'وب‌سایت' : 'Website'
          ]) {
            final link = find.text(label);
            expect(link, findsOneWidget);
            expect(find.ancestor(of: link, matching: find.byType(InkWell)),
                findsNothing);
            await t.tap(link);
            await t.pump();
            expect(find.text(dianProduct), findsNWidgets(2));
          }
          await t.runAsync(() async {
            final img = await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage();
            final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
            await File(
                    '${Directory.systemTemp.path}/qc-about-${b.lang}-$dark.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            img.dispose();
          });
        });
      }
    }
  }
  for (final width in [1280.0, 1024.0, 800.0]) {
    for (final lang in ['fa', 'en']) {
      for (final dark in [false, true]) {
        for (final scale in [1.0, 1.25, 1.5, 2.0]) {
          final name = '$width-$lang-$dark-$scale';
          testWidgets(name, (t) async {
            b.lang = lang;
            t.view.devicePixelRatio = 1;
            t.view.physicalSize = Size(width, width == 1280 ? 814 : 600);
            addTearDown(t.view.reset);
            final key = GlobalKey();
            await t.pumpWidget(MaterialApp(
                theme: professionalTheme(
                    dark ? MyTheme.darkTheme : MyTheme.lightTheme,
                    persian: lang == "fa"),
                home: Builder(
                    builder: (c) => MediaQuery(
                        data: MediaQuery.of(c)
                            .copyWith(textScaler: TextScaler.linear(scale)),
                        child: RepaintBoundary(
                            key: key,
                            child: Scaffold(
                                body: ProfessionalHome(stopped: stopped)))))));
            await t.pump();
            await t.pump(const Duration(milliseconds: 300));
            if (scale == 1 && width == 1280) {
              await t.runAsync(() async {
                final image = await (key.currentContext!.findRenderObject()
                        as RenderRepaintBoundary)
                    .toImage();
                final bytes =
                    await image.toByteData(format: ui.ImageByteFormat.png);
                await File('${Directory.systemTemp.path}/qc-$name.png')
                    .writeAsBytes(bytes!.buffer.asUint8List());
                image.dispose();
              });
            }
            if (scale == 1 && width == 1280) {
              final book = find.text(lang == 'fa' ? 'دفترچه آدرس' : 'Address book');
              expect(book, findsNWidgets(2));
              final mouse = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
              await mouse.addPointer();
              await mouse.moveTo(t.getCenter(book.first));
              await t.pumpAndSettle();
              final menu = t.widget<InkWell>(find.ancestor(
                  of: book.first, matching: find.byType(InkWell)).first);
              expect(menu.hoverColor, dianMenuHover);
              expect(t.widget<Text>(book.first).style!.color, Colors.white);
              await mouse.removePointer();
              for (final entry in [book.first, book.last]) {
                await t.tap(entry);
                await t.pumpAndSettle();
                expect(find.text(professionalUnavailable(lang == 'fa')), findsOneWidget);
                expect(find.text('Login'), findsNothing);
                await t.tap(find.text(lang == 'fa' ? 'تأیید' : 'OK'));
                await t.pumpAndSettle();
              }
            }
            expect(find.text('2024/03/05'), findsOneWidget);
            expect(find.text('testPW'), findsNothing);
            await t.ensureVisible(find.byIcon(Icons.visibility_outlined));
            await t.pump();
            await t.tap(find.byIcon(Icons.visibility_outlined));
            await t.pump();
            expect(find.text('testPW'), findsOneWidget);
            gFFI.serverModel.serverPasswd.text = 'rotated';
            await t.pump();
            expect(find.text('rotated'), findsNothing);
            gFFI.serverModel.serverPasswd.text = 'testPW';
            await t.pumpWidget(const SizedBox.shrink());
          });
        }
      }
    }
  }
}
