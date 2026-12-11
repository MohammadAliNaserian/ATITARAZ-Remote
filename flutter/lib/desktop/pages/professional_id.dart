import '../../common/formatter/id_formatter.dart';

/// Normalize only the numeric ID, preserving named hosts and routing suffixes.
String professionalId(String text) {
  final id = trimID(text);
  final numeric = RegExp(r'^[0-9۰-۹٠-٩]+(?=$|[/@\\])').firstMatch(id);
  if (numeric == null) return id;
  return id.replaceRange(
      0,
      numeric.end,
      String.fromCharCodes(
        numeric.group(0)!.codeUnits.map((n) => n >= 0x6f0
            ? n - 0x6f0 + 48
            : n >= 0x660
                ? n - 0x660 + 48
                : n),
      ));
}
