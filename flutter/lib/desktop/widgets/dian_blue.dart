import 'dian_accent.dart';
import 'package:flutter/material.dart';

Color get dianBlue => DianAccent.tone(0xff075ad9, 0xffc2410c);
Color get dianNavy => DianAccent.tone(0xff021a4d, 0xff392215);
LinearGradient get dianGradient => DianAccent.orange
    ? const LinearGradient(
        colors: [Color(0xff742609), Color(0xffc2410c), Color(0xff832708)])
    : const LinearGradient(
        colors: [Color(0xff002262), Color(0xff093da8), Color(0xff001659)],
      );

class DianTitleIcon extends StatelessWidget {
  const DianTitleIcon({super.key});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: LinearGradient(
                colors: [DianAccent.tone(0xff0099ff, 0xfffc8c35), dianBlue])),
        padding: const EdgeInsets.all(2),
        child: const CustomPaint(size: Size.square(15), painter: _Mark()),
      );
}

class DianBanner extends StatelessWidget {
  final String title;
  final VoidCallback? chooseServer;
  const DianBanner(this.title, {super.key, this.chooseServer});

  @override
  Widget build(BuildContext context) {
    final home = chooseServer != null;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: dianGradient),
      child: CustomPaint(
        painter: _Waves(DianAccent.orange),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: chooseServer,
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: 16, vertical: home ? 14 : 10),
              child: Row(textDirection: TextDirection.ltr, children: [
                CustomPaint(
                    size: Size.square(home ? 54 : 31), painter: const _Mark()),
                if (home)
                  Container(
                      height: 36,
                      width: 1,
                      color: Colors.white60,
                      margin: const EdgeInsets.only(left: 12)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                  crossAxisAlignment: home
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.stretch,
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: home ? 21 : 18)),
                    if (home)
                      const Text('Quick Support',
                          style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                )),
                if (home)
                  Icon(Icons.headset_mic_outlined,
                      color: DianAccent.tone(0xff47efff, 0xffffdc99), size: 42),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Waves extends CustomPainter {
  const _Waves(this.warm);
  final bool warm;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 1, 1));
    for (final flip in [false, true]) {
      final wave = Path()
        ..moveTo(0, .67)
        ..cubicTo(.26, 1.58, .65, .76, .82, -.08)
        ..lineTo(1, -.08)
        ..cubicTo(.66, .04, .57, 1.6, 0, .92)
        ..close();
      if (flip) {
        canvas.translate(1, 1.3);
        canvas.scale(-1, -1);
      }
      canvas.drawPath(
          wave,
          Paint()
            ..shader = LinearGradient(colors: [
              const Color(0x000382ff),
              flip
                  ? DianAccent.tone(0x791acbff, 0x79ff9a33)
                  : DianAccent.tone(0xe63fefff, 0xe6ffcc76),
              const Color(0x000381ff)
            ], stops: [
              .18,
              flip ? .33 : .71,
              1
            ]).createShader(const Rect.fromLTWH(0, 0, 1, 1)));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => warm != oldDelegate.warm;
}

class _Mark extends CustomPainter {
  const _Mark();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final path = Path()
      ..moveTo(6, 9)
      ..lineTo(64, 9)
      ..cubicTo(119, 9, 101, 92, 42, 92)
      ..lineTo(2, 92)
      ..lineTo(23, 35)
      ..lineTo(45, 35)
      ..lineTo(31, 73)
      ..lineTo(46, 73)
      ..cubicTo(76, 73, 90, 28, 60, 28)
      ..lineTo(15, 28)
      ..close();
    canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xff76d2ff), Colors.white])
              .createShader(const Rect.fromLTWH(0, 0, 100, 100)));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Mark oldDelegate) => false;
}

Widget dianResult(IconData icon, Color color, String message,
        [String? detail]) =>
    Column(mainAxisSize: MainAxisSize.min, children: [
      CircleAvatar(
          radius: 34,
          backgroundColor: color.withOpacity(.12),
          child: Icon(icon, size: 40, color: color)),
      const SizedBox(height: 14),
      SelectableText(message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      if (detail != null)
        SelectableText(detail, textDirection: TextDirection.ltr),
    ]);

Widget blueActions(Widget cancel, Widget submit) => Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(flex: 10, child: cancel),
        const SizedBox(width: 10),
        Expanded(flex: 13, child: submit),
      ],
    );
