import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/professional/professional_database.dart';
import 'package:flutter_hbb/professional/settings_store.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('preferences survive reopening and replace the singleton row', () async {
    final folder = await Directory.systemTemp.createTemp('dian-settings-');
    final path = p.join(folder.path, 'test.sqlite');
    Database? db;
    try {
      final first = await ProfessionalDatabase.open(databaseFactoryFfi, path);
      db = first;
      final store = ProfessionalSettingsStore(first);
      final defaults = await store.load();
      expect(defaults.persian, isTrue);
      expect(defaults.themeMode, ThemeMode.system);
      await store.save(const ProfessionalPreferences(themeMode: ThemeMode.light));
      await store.save(const ProfessionalPreferences(
          persian: false, themeMode: ThemeMode.dark));
      await first.close();
      db = null;
      final reopened = await ProfessionalDatabase.open(databaseFactoryFfi, path);
      db = reopened;
      final restored = await ProfessionalSettingsStore(reopened).load();
      expect(restored.persian, isFalse);
      expect(restored.themeMode, ThemeMode.dark);
      expect(await reopened.query('preferences'), hasLength(1));
    } finally {
      await db?.close();
      await folder.delete(recursive: true);
    }
  });

  test('schema one migration preserves existing company records', () async {
    final folder = await Directory.systemTemp.createTemp('dian-migration-');
    final path = p.join(folder.path, 'test.sqlite');
    Database? db;
    try {
      final original = await ProfessionalDatabase.open(databaseFactoryFfi, path);
      db = original;
      await original.insert('companies', {
        'id': 'c1', 'name': 'Company A', 'created_at': '2026-01-01',
      });
      // Reconstruct the v1 layout by removing the sole v2 table.
      await original.execute('DROP TABLE preferences');
      await original.setVersion(1);
      await original.close();
      db = null;
      final upgraded = await ProfessionalDatabase.open(databaseFactoryFfi, path);
      db = upgraded;
      expect(await upgraded.getVersion(), 2);
      expect((await upgraded.query('companies')).single['name'], 'Company A');
      expect((await ProfessionalSettingsStore(upgraded).load()).persian, isTrue);
    } finally {
      await db?.close();
      await folder.delete(recursive: true);
    }
  });
}
