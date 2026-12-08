import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ProfessionalPreferences {
  const ProfessionalPreferences({
    this.persian = true,
    this.themeMode = ThemeMode.system,
  });

  final bool persian;
  final ThemeMode themeMode;
}

/// Stores non-secret UI preferences only.
class ProfessionalSettingsStore {
  ProfessionalSettingsStore(this.database);

  final Database database;

  Future<ProfessionalPreferences> load() async {
    final rows = await database.query('preferences',
        where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) return const ProfessionalPreferences();
    final row = rows.single;
    return ProfessionalPreferences(
      persian: row['persian'] == 1,
      themeMode: ThemeMode.values.byName(row['theme'] as String),
    );
  }

  Future<void> save(ProfessionalPreferences preferences) async {
    await database.insert(
      'preferences',
      {
        'id': 1,
        'persian': preferences.persian ? 1 : 0,
        'theme': preferences.themeMode.name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
