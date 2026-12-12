import 'dart:io';
import 'package:win32/win32.dart' show WindowsException;
import 'package:win32_registry/win32_registry.dart';

enum DianRegistration { disabled, active, moved, conflict }

class DianRegistry {
  static const _classes = r'Software\Classes';
  static const _owner = 'DIAN.EasyDesk.Professional';
  static const _app = 'DIAN EasyDesk Professional';
  static const _command = r'shell\open\command';
  final String executable;
  final String scheme;
  DianRegistry(this.executable, {this.scheme = 'dian'});

  static DianRegistry? current() {
    final path = Platform.environment['DIAN_PROFESSIONAL_EXE'];
    if (!Platform.isWindows ||
        path == null ||
        !File(path).isAbsolute ||
        !path.toLowerCase().endsWith('.exe') ||
        !File(path).existsSync()) return null;
    return DianRegistry(path);
  }

  String get command => '"$executable" --dian-url "%1"';
  String get _root => '$_classes\\$scheme';

  RegistryKey? _open(RegistryHive hive, String path) {
    try {
      return Registry.openPath(hive, path: path);
    } on WindowsException catch (e) {
      final code = e.hr & 0xffff;
      if (code == 2 || code == 3) return null;
      rethrow;
    }
  }

  DianRegistration inspect() {
    final key = _open(RegistryHive.currentUser, _root);
    if (key == null) {
      final existing = _open(RegistryHive.classesRoot, scheme);
      existing?.close();
      return existing == null
          ? DianRegistration.disabled
          : DianRegistration.conflict;
    }
    try {
      if (key.getValueAsString('DianOwner') != _owner)
        return DianRegistration.conflict;
      final cmd = _open(RegistryHive.currentUser, '$_root\\$_command');
      try {
        return key.getValueAsString('URL Protocol') == '' &&
                cmd?.getValueAsString('') == command
            ? DianRegistration.active
            : DianRegistration.moved;
      } finally {
        cmd?.close();
      }
    } finally {
      key.close();
    }
  }

  void setEnabled(bool enable) {
    final previous = inspect();
    if (previous == DianRegistration.conflict)
      throw StateError('Scheme already in use');
    if (!enable && previous == DianRegistration.disabled) return;
    if (enable &&
        (!File(executable).existsSync() ||
            !File(executable).isAbsolute ||
            !executable.toLowerCase().endsWith('.exe') ||
            executable.contains('"'))) {
      throw StateError('Invalid portable path');
    }
    final classes = Registry.openPath(RegistryHive.currentUser,
        path: _classes, desiredAccessRights: AccessRights.allAccess);
    try {
      if (!enable) {
        classes.deleteKey(scheme, recursive: true);
        return;
      }
      final key = classes.createKey(scheme);
      try {
        void put(RegistryKey k, String name, String value) =>
            k.createValue(RegistryValue(name, RegistryValueType.string, value));
        void child(String path, String value) {
          final sub = key.createKey(path);
          try {
            put(sub, '', value);
          } finally {
            sub.close();
          }
        }

        put(key, 'DianOwner', _owner);
        put(key, '', 'URL:$_app');
        put(key, 'FriendlyTypeName', _app);
        child('DefaultIcon', '"$executable",0');
        child('shell', 'open');
        child(_command, command);
        put(key, 'URL Protocol', '');
      } finally {
        key.close();
      }
    } finally {
      classes.close();
    }
  }
}
