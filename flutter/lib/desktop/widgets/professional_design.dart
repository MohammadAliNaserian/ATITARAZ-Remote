import 'dian_accent.dart';
import 'package:flutter/material.dart';
import '../professional_window.dart';
import 'dian_brand.dart';

Color get dianNavy => DianAccent.tone(0xff091a36, 0xff392215);
Color get dianBlue => DianAccent.tone(0xff075ae0, 0xffc2410c);
const dianProduct = 'DIAN EasyDesk Professional';

Color get dianMenuHover => DianAccent.tone(0xff204b80, 0xff80380f);

String professionalUnavailable(bool persian) => persian
    ? 'در نسخه شما فعال نیست'
    : 'This feature is not available in your version.';

Future<void> showProfessionalUnavailable(BuildContext context, bool persian) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          title: Text(persian ? 'دفترچه آدرس' : 'Address book'),
          content: Text(professionalUnavailable(persian)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(persian ? 'تأیید' : 'OK'),
            ),
          ],
        ),
      ),
    );

/// Preserve RustDesk extensions used by session, file and peer widgets.
ThemeData professionalTheme(ThemeData base, {required bool persian}) {
  if (!professionalWindow) return base;
  final dark = base.brightness == Brightness.dark;
  final surface = dark
      ? DianAccent.tone(0xff182d48, 0xff392b24)
      : DianAccent.tone(0xfff8fbff, 0xfffff9f2);
  final background = dark
      ? DianAccent.tone(0xff10213a, 0xff291f1b)
      : DianAccent.tone(0xffe6effc, 0xffffebd5);
  final primary = dark ? DianAccent.tone(0xff80caff, 0xffffbd80) : dianBlue;
  TextTheme type(TextTheme t) => t.apply(
      fontFamily: persian ? 'Vazirmatn' : 'Segoe UI',
      fontFamilyFallback: const ['Vazirmatn', 'Segoe UI']);
  final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: dark ? Colors.white12 : Colors.white));
  return base.copyWith(
    textTheme: type(base.textTheme),
    primaryTextTheme: type(base.primaryTextTheme),
    scaffoldBackgroundColor: background,
    cardColor: surface,
    dialogBackgroundColor: surface,
    primaryColor: primary,
    colorScheme: base.colorScheme
        .copyWith(primary: primary, secondary: primary, surface: surface),
    cardTheme: base.cardTheme.copyWith(
        color: surface,
        shape: shape,
        elevation: 3,
        shadowColor: const Color(0x30295992)),
    dialogTheme:
        base.dialogTheme.copyWith(backgroundColor: surface, shape: shape),
    appBarTheme: base.appBarTheme
        .copyWith(backgroundColor: dianNavy, foregroundColor: Colors.white),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: dark ? dianNavy : Colors.white,
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: primary))),
  );
}

class ProfessionalSection extends StatelessWidget {
  const ProfessionalSection(
      {super.key,
      required this.title,
      required this.icon,
      required this.child,
      this.inset = true});
  final String title;
  final IconData icon;
  final Widget child;
  final bool inset;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      CustomPaint(
          painter: DianBrand(banner: true, warm: DianAccent.orange),
          child: SizedBox(
              height: 68,
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(children: [
                    Icon(icon,
                        size: 27,
                        color: DianAccent.orange
                            ? DianAccent.highlight
                            : Colors.lightBlueAccent),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700))),
                    const SizedBox(width: 8),
                    const CustomPaint(size: Size(38, 34), painter: DianBrand()),
                  ])))),
      Expanded(
          child: inset
              ? Card(
                  margin: const EdgeInsets.all(12),
                  child:
                      Padding(padding: const EdgeInsets.all(10), child: child))
              : child)
    ]);
  }
}

/// Leave the two entries visible without a browser action.
class ProfessionalAboutLinks extends StatelessWidget {
  const ProfessionalAboutLinks({super.key, required this.persian});
  final bool persian;
  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 18, runSpacing: 8, children: [
        for (final label in [
          persian ? 'بیانیه حریم خصوصی' : 'Privacy Statement',
          persian ? 'وب‌سایت' : 'Website'
        ])
          Semantics(
              enabled: false,
              child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(label,
                      style: TextStyle(
                          color: Theme.of(context).disabledColor,
                          decoration: TextDecoration.underline))))
      ]);
}

class ProfessionalAbout extends StatelessWidget {
  const ProfessionalAbout(
      {super.key,
      required this.persian,
      required this.version,
      required this.buildDate,
      required this.fingerprint,
      required this.id,
      required this.license});
  final bool persian;
  final String version, buildDate, fingerprint, id, license;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final facts = {
      persian ? 'نسخه' : 'Version': version,
      persian ? 'تاریخ ساخت' : 'Build date': buildDate,
      persian ? 'شناسه سیستم' : 'System ID': id,
      persian ? 'اثر انگشت' : 'Fingerprint': fingerprint,
    };
    return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: ColoredBox(
                                    color: dianBlue,
                                    child: Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CustomPaint(
                                            size: Size(44, 39),
                                            painter: DianBrand())))),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(persian ? 'درباره نرم‌افزار' : 'About',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold)),
                                  Text(dianProduct,
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w600)),
                                ]))
                          ]),
                          const SizedBox(height: 16),
                          for (final fact in facts.entries) ...[
                            const Divider(height: 1),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Row(children: [
                                  Expanded(flex: 2, child: Text(fact.key)),
                                  Expanded(
                                      flex: 3,
                                      child: SelectableText(
                                          fact.value.isEmpty ? '—' : fact.value,
                                          textDirection: TextDirection.ltr,
                                          textAlign: persian
                                              ? TextAlign.left
                                              : TextAlign.right))
                                ]))
                          ],
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          ProfessionalAboutLinks(persian: persian),
                          const SizedBox(height: 12),
                          Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: dianNavy,
                                  borderRadius: BorderRadius.circular(12)),
                              child: SelectableText(
                                  'Copyright © ${DateTime.now().year} Purslane Tech Pte. Ltd.\n$license',
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                      color: Colors.white, height: 1.55))),
                        ])))));
  }
}
