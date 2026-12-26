import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

const List<String> kIdeaTags = ['Idea', 'Opener', 'Peak', 'Sample', 'Mashup'];

class VaultRepository {
  VaultRepository(this._db);

  final AppDatabase _db;

  Stream<List<TrackIdea>> watchAllIdeas() {
    final query = _db.select(_db.trackIdeas)
      ..orderBy([
        (t) => OrderingTerm(expression: t.isDone, mode: OrderingMode.asc),
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Future<List<TrackIdea>> getAllIdeas() {
    final query = _db.select(_db.trackIdeas)
      ..orderBy([
        (t) => OrderingTerm(expression: t.isDone, mode: OrderingMode.asc),
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);
    return query.get();
  }

  Future<void> upsertIdea(TrackIdea idea) {
    return _db.into(_db.trackIdeas).insertOnConflictUpdate(idea);
  }

  Future<void> toggleDone(TrackIdea idea) {
    return upsertIdea(idea.copyWith(isDone: !idea.isDone));
  }

  Future<void> deleteIdea(String id) {
    return (_db.delete(_db.trackIdeas)..where((t) => t.id.equals(id))).go();
  }

  Future<void> mergeIdeas(List<TrackIdea> ideas) async {
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.trackIdeas, ideas);
    });
  }

  static List<TrackIdea> filterIdeas(
    List<TrackIdea> ideas, {
    String query = '',
    String? tagFilter,
    bool? doneFilter,
  }) {
    final q = query.trim().toLowerCase();
    final tagLower = tagFilter?.trim().toLowerCase();

    return ideas.where((idea) {
      if (doneFilter != null && idea.isDone != doneFilter) return false;

      if (tagLower != null && tagLower.isNotEmpty) {
        if (idea.tag.toLowerCase() != tagLower) return false;
      }

      if (q.isNotEmpty) {
        final haystack =
            '${idea.title} ${idea.artist} ${idea.notes} ${idea.tag} ${idea.camelotKey ?? ''}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }

      return true;
    }).toList();
  }
}
