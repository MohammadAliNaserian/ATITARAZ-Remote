import 'dian_accent.dart';
import 'package:flutter/material.dart';
import 'dian_blue.dart';

class BlueHome extends StatelessWidget {
  final bool fa, dark;
  final Widget status, warning;
  final TextEditingController id, password;
  final VoidCallback choose, test, copyId, copyAll, request, language, theme;
  final ValueChanged<bool>? changeAccent;
  final VoidCallback? refresh, permanent;

  const BlueHome(
      {super.key,
      required this.fa,
      required this.dark,
      required this.status,
      required this.warning,
      required this.id,
      required this.password,
      required this.choose,
      required this.test,
      required this.copyId,
      required this.copyAll,
      required this.request,
      required this.language,
      required this.theme,
      this.changeAccent,
      required this.refresh,
      required this.permanent});

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : dianNavy;
    final accent = dark
        ? DianAccent.tone(0xff99d6ff, 0xffffbd80)
        : DianAccent.tone(0xff0348c4, 0xff9a3412);
    final card = dark
        ? DianAccent.tone(0xff192e4c, 0xff392b24)
        : DianAccent.tone(0xfff2f9ff, 0xfffff7ed);
    String tr(String f, String e) => fa ? f : e;
    Widget field(String label, TextEditingController controller, bool secret) {
      final action = secret ? refresh : copyId;
      return Stack(alignment: Alignment.centerLeft, children: [
        Padding(
            padding: const EdgeInsets.only(left: 46),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(textDirection: TextDirection.rtl, children: [
                    Icon(
                        secret
                            ? Icons.lock_outline
                            : Icons.desktop_windows_outlined,
                        color: accent,
                        size: 23),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(label,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 16))),
                  ]),
                  Padding(
                      padding: const EdgeInsets.only(right: 32),
                      child: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: controller,
                          builder: (_, value, __) => SelectableText(value.text,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  fontSize: secret ? 26 : 31,
                                  height: 1.35,
                                  fontWeight: FontWeight.w800,
                                  color: ink)))),
                ])),
        IconButton.filledTonal(
            onPressed: action,
            style: IconButton.styleFrom(
                backgroundColor: accent.withOpacity(.09),
                foregroundColor: accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9))),
            icon: Icon(secret ? Icons.refresh : Icons.copy_outlined)),
      ]);
    }

    Widget button(String text, IconData icon, VoidCallback onTap,
        {bool primary = false, bool soft = false}) {
      final shape =
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
      return Material(
          color: Colors.transparent,
          child: Ink(
              decoration: ShapeDecoration(
                  shape: shape.copyWith(
                      side: primary
                          ? BorderSide.none
                          : BorderSide(color: accent.withOpacity(.45))),
                  gradient: primary
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                              DianAccent.tone(0xff0079ff, 0xffd64b0b),
                              DianAccent.tone(0xff0030b5, 0xff9a3008)
                            ])
                      : null,
                  color: primary
                      ? null
                      : soft
                          ? (dark
                              ? dianNavy
                              : DianAccent.tone(0xffd5ecff, 0xffffedd5))
                          : card),
              child: TextButton.icon(
                  style: TextButton.styleFrom(
                      minimumSize: Size(double.infinity, primary ? 48 : 44),
                      shape: shape,
                      foregroundColor: primary ? Colors.white : ink,
                      textStyle: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  onPressed: onTap,
                  icon: Icon(icon, size: 22),
                  label: Text(text, textAlign: TextAlign.center))));
    }

    return ColoredBox(
        color: dark ? dianNavy : DianAccent.tone(0xffdff3ff, 0xffffebd5),
        child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(children: [
                  DianBanner('DIAN EasyDesk', chooseServer: choose),
                  Expanded(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(children: [
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(child: status),
                                      Flexible(
                                          child: TextButton.icon(
                                              style: TextButton.styleFrom(
                                                  foregroundColor: accent,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 3)),
                                              onPressed: test,
                                              icon: const Icon(
                                                  Icons.monitor_heart_outlined,
                                                  size: 20),
                                              label: Text(
                                                  tr('تست ارتباط پشتیبانی',
                                                      'Test support connection'),
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                      fontSize: 13)))),
                                    ])),
                            warning,
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 17),
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [
                                      dark ? dianNavy : Colors.white,
                                      card
                                    ]),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: accent.withOpacity(.12)),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Color(0x29144e8c),
                                          blurRadius: 9,
                                          offset: Offset(0, 4))
                                    ]),
                                child: Column(children: [
                                  field(
                                      tr('شناسه اتصال شما',
                                          'Your connection ID'),
                                      id,
                                      false),
                                  Divider(
                                      height: 28,
                                      color: accent.withOpacity(.17)),
                                  field(
                                      tr('رمز عبور موقت', 'One-time password'),
                                      password,
                                      true)
                                ])),
                            const SizedBox(height: 16),
                            button(
                                tr('کپی اطلاعات اتصال',
                                    'Copy connection details'),
                                Icons.copy_outlined,
                                copyAll,
                                soft: true),
                            const SizedBox(height: 8),
                            button(
                                tr('درخواست ریموت', 'Remote support request'),
                                Icons.headset_mic_outlined,
                                request,
                                primary: true),
                            if (permanent != null) ...[
                              const SizedBox(height: 8),
                              button(
                                  tr('تنظیم رمز عبور ثابت',
                                      'Set permanent password'),
                                  Icons.lock_outline,
                                  permanent!)
                            ],
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Row(children: [
                                  Icon(Icons.verified_user_outlined,
                                      color: accent, size: 17),
                                  const SizedBox(width: 5),
                                  Expanded(
                                      child: Text(
                                          tr('اطلاعات اتصال را فقط با کارشناس مورد اعتماد خود به اشتراک بگذارید.',
                                              'Share connection details only with a trusted technician.'),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: ink, fontSize: 11.5)))
                                ])),
                          ]))),
                  Divider(height: 1, color: accent.withOpacity(.16)),
                  Row(textDirection: TextDirection.ltr, children: [
                    IconButton(
                        onPressed: theme,
                        icon: Icon(
                            dark ? Icons.light_mode : Icons.dark_mode_outlined,
                            color: ink,
                            size: 20)),
                    const Spacer(),
                    if (changeAccent != null) ...[
                      DianPicker(fa: fa, onChanged: changeAccent!),
                      const Spacer(),
                    ],
                    TextButton(
                        onPressed: language,
                        child: Text('FA / EN',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(color: ink))),
                  ]),
                  Container(
                      width: double.infinity,
                      color: dianNavy,
                      padding: const EdgeInsets.all(9),
                      child: Text(
                          tr('دسترسی امن، ارتباط آسان',
                              'Secure access, effortless connection'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14))),
                ]))));
  }
}
