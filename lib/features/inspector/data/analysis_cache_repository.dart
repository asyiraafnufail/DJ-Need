import 'dart:convert';

import '../../../core/database/app_database.dart';

class AnalysisCacheRepository {
  AnalysisCacheRepository(this._db);

  final AppDatabase _db;

  Future<AnalysisCacheEntry?> getByHash(String fileHash) {
    return (_db.select(_db.analysisCache)
          ..where((t) => t.fileHash.equals(fileHash)))
        .getSingleOrNull();
  }

  Future<void> save(AnalysisCacheEntry entry) {
    return _db.into(_db.analysisCache).insertOnConflictUpdate(entry);
  }

  static String encodeEnergyBars(List<double> bars) {
    return jsonEncode(bars);
  }

  static List<double> decodeEnergyBars(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded.map((e) => (e as num).toDouble()).toList();
      }
    } catch (_) {
      // Ignore corrupted cache bar payload.
    }
    return const [];
  }
}
