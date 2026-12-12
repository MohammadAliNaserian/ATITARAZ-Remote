import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/dian_link.dart';
import 'package:flutter_hbb/desktop/dian_registry.dart';
import 'package:win32_registry/win32_registry.dart';

void main() {
  test('literal DIAN numeric IDs only', () {
    for (final id in ['1', '123456789', '0123456789012345']) {
      expect(dianRemoteId('dian://connect/$id'), id);
    }
    for (final id in [
      '',
      '000',
      '1/2',
      '1?password=test',
      '1#x',
      '1@server',
      '1?key=x',
      '12345678901234567',
      '۱۲۳',
      '%31',
      '12\n',
      '12\u0000',
      '1" --install',
      '1;foo',
      '1&x',
      '1|x',
      '1 2',
      '1/../2'
    ]) {
      expect(dianRemoteId('dian://connect/$id'), isNull);
    }
    for (final url in [
      'dian://config/1',
      'dian://test/',
      'rustdesk://connect/1',
      'dian://user@connect/1',
      'dian://connect:100/1'
    ]) {
      expect(dianRemoteId(url), isNull);
    }
  });
  test('portable command uses a quoted path and one isolated argument', () {
    final reg =
        DianRegistry(r'C:\DIAN Support\برنامه\DIAN-EasyDesk-Professional.exe');
    expect(reg.command,
        r'"C:\DIAN Support\برنامه\DIAN-EasyDesk-Professional.exe" --dian-url "%1"');
  });
  test('per-user registration, move, repair and removal on Windows', () {
    final tmp = Directory.systemTemp.createTempSync('DIAN test ');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final scheme = 'dian-test-$pid';
    DianRegistry file(String path) =>
        DianRegistry(File('${tmp.path}\\$path.exe').createSyncAndReturn(),
            scheme: scheme);
    final first = file('نسخه اصلی');
    final second = file('moved');
    expect(first.inspect(), DianRegistration.disabled);
    addTearDown(() => first.setEnabled(false));
    first.setEnabled(true);
    expect(first.inspect(), DianRegistration.active);
    final key = Registry.openPath(RegistryHive.currentUser,
        path: 'Software\\Classes\\$scheme');
    try {
      expect(key.getValueAsString(''), 'URL:DIAN EasyDesk Professional');
      expect(key.getValueAsString('URL Protocol'), '');
      expect(
          key.getValue('', path: r'shell\open\command')?.data, first.command);
    } finally {
      key.close();
    }
    expect(second.inspect(), DianRegistration.moved);
    second.setEnabled(true);
    expect(second.inspect(), DianRegistration.active);
    second.setEnabled(false);
    expect(first.inspect(), DianRegistration.disabled);
  }, skip: !Platform.isWindows);
}

extension on File {
  String createSyncAndReturn() {
    createSync();
    return path;
  }
}
