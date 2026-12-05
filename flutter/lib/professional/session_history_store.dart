import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Reads recorded sessions only. Never fabricates remote connection events.
class ProfessionalSessionHistoryStore {
  ProfessionalSessionHistoryStore(this._db);
  final Database _db;

  Future<List<Map<String, Object?>>> list({
    String? deviceId,
    int limit = 100,
    int offset = 0,
  }) async {
    if (limit < 1 || limit > 500 || offset < 0) {
      throw ArgumentError('Invalid history page');
    }
    return _db.rawQuery(
      'SELECT s.id, s.device_id, s.remote_id, s.started_at, s.ended_at, '
      's.outcome, s.notes, d.name AS device_name '
      'FROM sessions s LEFT JOIN devices d ON d.id = s.device_id '
      'WHERE (? IS NULL OR s.device_id = ?) '
      'ORDER BY s.started_at DESC, s.id DESC LIMIT ? OFFSET ?',
      [deviceId, deviceId, limit, offset],
    );
  }

  /// Notes are local metadata, not credentials.
  Future<bool> updateNotes(String sessionId, String notes) async {
    if (sessionId.trim().isEmpty) {
      throw ArgumentError('Session ID is required');
    }
    return await _db.update('sessions', {'notes': notes},
        where: 'id = ?', whereArgs: [sessionId]) == 1;
  }
}
