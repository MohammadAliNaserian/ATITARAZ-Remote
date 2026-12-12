import 'dart:math' as math;
import 'package:flutter/material.dart';

class DianBrand extends CustomPainter {
  const DianBrand({this.banner = false});
  final bool banner;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint();
    if (banner) {
      paint.shader = const LinearGradient(
              colors: [Color(0xff102480), Color(0xff315baa), Color(0xff122e61)])
          .createShader(rect);
      canvas.drawRect(rect, paint);
      canvas.save();
      canvas.scale(size.width / 1068, size.height / 108);
      paint.shader = const LinearGradient(colors: [
        Colors.transparent,
        Color(0x883b9cff),
        Colors.transparent
      ]).createShader(const Rect.fromLTWH(200, 0, 500, 108));
      canvas.drawPath(
          Path()
            ..moveTo(100, 108)
            ..cubicTo(450, 95, 360, 104, 520, 0)
            ..lineTo(610, 0)
            ..cubicTo(485, 48, 560, 102, 100, 108),
          paint);
      paint.shader = const LinearGradient(
              colors: [Color(0x00104dca), Color(0x660035da), Color(0x0038a3ff)])
          .createShader(const Rect.fromLTWH(0, 0, 800, 108));
      canvas.drawPath(
          Path()
            ..moveTo(0, 78)
            ..cubicTo(225, -74, 346, 107, 558, 72)
            ..quadraticBezierTo(393, 118, 0, 108)
            ..close(),
          paint);
      paint.shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0x503498ff),
            Color(0x887cdcff)
          ]).createShader(const Rect.fromLTWH(0, 87, 1068, 21));
      canvas.drawRect(const Rect.fromLTWH(0, 87, 1068, 21), paint);
      canvas.restore();
      return;
    }
    canvas.scale(size.width / 80, size.height / 70);
    paint.shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff53ccff), Colors.white, Color(0xffdaeeff)])
        .createShader(const Rect.fromLTWH(0, 0, 80, 70));
    canvas.drawPath(
        Path()
          ..moveTo(3, 1)
          ..lineTo(49, 1)
          ..cubicTo(94, 1, 86, 69, 39, 69)
          ..lineTo(0, 69)
          ..lineTo(20, 21)
          ..lineTo(37, 21)
          ..lineTo(23, 54)
          ..lineTo(39, 54)
          ..cubicTo(65, 54, 72, 16, 48, 16)
          ..lineTo(10, 16)
          ..close(),
        paint);
  }

  @override
  bool shouldRepaint(DianBrand oldDelegate) => banner != oldDelegate.banner;
}

class ProfessionalDashboard extends StatelessWidget {
  const ProfessionalDashboard(
      {super.key,
      required this.fa,
      required this.warning,
      required this.destination,
      required this.identity,
      required this.recent,
      required this.quick});
  final bool fa;
  final Widget warning, destination, identity, recent, quick;
  static const gap = SizedBox(width: 14, height: 14);
  Widget caption(String text,
          {double size = 17, Color? color, bool bold = true}) =>
      Text(text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: size,
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400));
  Widget header() => CustomPaint(
      painter: const DianBrand(banner: true),
      child: SizedBox(
          height: 108,
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(children: [
                const Icon(Icons.desktop_windows_outlined,
                    size: 38, color: Colors.lightBlueAccent),
                gap,
                Expanded(
                    child: caption(
                        fa
                            ? 'دسترسی و پشتیبانی از راه دور'
                            : 'Remote access and support',
                        color: Colors.white,
                        size: 20)),
                Flexible(
                    child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FittedBox(
                            child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Row(children: [
                                  const CustomPaint(
                                      size: Size(80, 70), painter: DianBrand()),
                                  gap,
                                  Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        caption('DIAN EasyDesk',
                                            size: 30, color: Colors.white),
                                        caption('Professional',
                                            size: 21,
                                            color: Colors.white,
                                            bold: false)
                                      ])
                                ])))))
              ]))));
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (_, box) {
        if (box.maxWidth <= 0) return const SizedBox.shrink();
        final width = math.max(810.0, box.maxWidth);
        final scale = box.maxWidth / width;
        return SingleChildScrollView(
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                  width: width,
                  child: Column(children: [
                    header(),
                    warning,
                    Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(children: [
                          SizedBox(
                              height: 334,
                              child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(flex: 61, child: destination),
                                    gap,
                                    Expanded(flex: 39, child: identity)
                                  ])),
                          gap,
                          SizedBox(
                              // Grow the scrollable row with the three two-line history entries.
                              height: math.max(
                                  280.0 +
                                      144 *
                                          math.max(
                                              0.0,
                                              MediaQuery.textScalerOf(context)
                                                          .scale(16) /
                                                      16 -
                                                  1),
                                  box.maxHeight / scale - 484),
                              child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: quick),
                                    gap,
                                    Expanded(flex: 2, child: recent)
                                  ]))
                        ]))
                  ]))));
      });
}
