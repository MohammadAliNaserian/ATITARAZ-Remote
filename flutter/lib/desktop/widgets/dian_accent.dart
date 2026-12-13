import 'package:flutter/material.dart';

/// The native local option is read once per desktop window, before runApp.
class DianAccent {
  static bool orange = false;
  static const ember = Color(0xffc2410c);
  static const highlight = Color(0xffffbd80);
  static Color tone(int blue, int warm) => Color(orange ? warm : blue);
  static void restore(String value) => orange = value == 'orange';
}

class DianPicker extends StatelessWidget {
  const DianPicker({super.key, required this.fa, required this.onChanged});
  final bool fa;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          for (final warm in [false, true])
            Semantics(
              selected: warm == DianAccent.orange,
              child: IconButton(
                tooltip: warm
                    ? (fa ? 'تم نارنجی' : 'Orange theme')
                    : (fa ? 'تم آبی' : 'Blue theme'),
                padding: const EdgeInsets.all(6),
                constraints:
                    const BoxConstraints.tightFor(width: 38, height: 38),
                onPressed: () {
                  if (warm != DianAccent.orange) onChanged(warm);
                },
                icon: Container(
                  decoration: BoxDecoration(
                      color: warm ? DianAccent.ember : const Color(0xff075ad9),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5)),
                  alignment: Alignment.center,
                  child: warm == DianAccent.orange
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ),
            ),
        ],
      );
}
