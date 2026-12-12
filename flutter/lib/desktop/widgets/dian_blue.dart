import 'package:flutter/material.dart';

const dianBlue = Color(0xff075ad9);
const dianNavy = Color(0xff0c2040);
const dianGradient = LinearGradient(
  colors: [Color(0xff10297d), Color(0xff075dd6), Color(0xff092557)],
);

class DianBanner extends StatelessWidget {
  final String title;
  final VoidCallback? chooseServer;
  const DianBanner(this.title, {super.key, this.chooseServer});

  @override
  Widget build(BuildContext context) {
    final home = chooseServer != null;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: dianGradient),
      child: CustomPaint(
        painter: const _Waves(),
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
                            fontSize: home ? 22 : 18)),
                    if (home)
                      const Text('Quick Support',
                          style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                )),
                if (home)
                  const Icon(Icons.headset_mic_outlined,
                      color: Color(0xff86dfff), size: 33),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Waves extends CustomPainter {
  const _Waves();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    for (final offset in [0.0, .13]) {
      canvas.drawPath(
          Path()
            ..moveTo(0, .82 - offset)
            ..cubicTo(.26, .12, .43, 1.52 - offset, .78, .28 + offset)
            ..quadraticBezierTo(.91, 0, 1, .21)
            ..lineTo(1, 1)
            ..lineTo(0, 1)
            ..close(),
          Paint()..color = const Color(0x2353d5ff));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => false;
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
