/// Parse the literal transport string before Uri normalization or decoding.
/// In particular no query, route, host override or CLI flags are accepted.
String? dianRemoteId(String raw) {
  const prefix = 'dian://connect/';
  if (!raw.startsWith(prefix)) return null;
  final id = raw.substring(prefix.length);
  if (id.isEmpty ||
      id.length > 16 ||
      id.codeUnits.any((c) => c < 48 || c > 57) ||
      id.codeUnits.every((c) => c == 48)) return null;
  return id;
}

const dianTestLink = 'dian://test/';
bool isDianLink(String raw) =>
    raw.length >= 5 && raw.substring(0, 5).toLowerCase() == 'dian:';
