import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class VaultRepository {
  VaultRepository(this._db);

  final AppDatabase _db;

  Stream<List<MashupPair>> watchAllPairs() {
    final query = _db.select(_db.mashupPairs)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Future<List<MashupPair>> getAllPairs() {
    final query = _db.select(_db.mashupPairs)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);
    return query.get();
  }

  Future<void> upsertPair(MashupPair pair) {
    return _db.into(_db.mashupPairs).insertOnConflictUpdate(pair);
  }

  Future<void> deletePair(String id) {
    return (_db.delete(_db.mashupPairs)..where((t) => t.id.equals(id))).go();
  }

  Future<void> replaceAllPairs(List<MashupPair> pairs) async {
    await _db.transaction(() async {
      await _db.delete(_db.mashupPairs).go();
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.mashupPairs, pairs);
      });
    });
  }

  Future<void> mergePairs(List<MashupPair> pairs) async {
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.mashupPairs, pairs);
    });
  }

  /// Pure local filtering helper for search query, Camelot key, and BPM range.
  static List<MashupPair> filterPairs(
    List<MashupPair> pairs, {
    String query = '',
    String? keyFilter,
    double? minBpm,
    double? maxBpm,
  }) {
    final q = query.trim().toLowerCase();
    final keyUpper = keyFilter?.trim().toUpperCase();

    return pairs.where((pair) {
      if (q.isNotEmpty) {
        final haystack =
            '${pair.trackATitle} ${pair.trackBTitle} ${pair.notes} ${pair.trackAKey} ${pair.trackBKey}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }

      if (keyUpper != null && keyUpper.isNotEmpty) {
        final matchesKey = pair.trackAKey.toUpperCase() == keyUpper ||
            pair.trackBKey.toUpperCase() == keyUpper;
        if (!matchesKey) return false;
      }

      final refBpm = pair.targetBpm ?? pair.trackABpm;
      if (minBpm != null && refBpm < minBpm) return false;
      if (maxBpm != null && refBpm > maxBpm) return false;

      return true;
    }).toList();
  }
}
