import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('AnalysisCacheEntry')
class AnalysisCache extends Table {
  @override
  String get tableName => 'analysis_cache';

  TextColumn get fileHash => text()();
  TextColumn get fileName => text()();
  IntColumn get durationMs => integer()();
  RealColumn get detectedBpm => real()();
  RealColumn get confidence => real()();
  TextColumn get bpmRange => text()();
  BoolColumn get hasTempoDrift => boolean().withDefault(const Constant(false))();
  TextColumn get energyBarsJson => text()();
  IntColumn get analyzedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {fileHash};
}

@DataClassName('TrackIdea')
class TrackIdeas extends Table {
  @override
  String get tableName => 'track_ideas';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artist => text().withDefault(const Constant(''))();
  TextColumn get tag => text().withDefault(const Constant('Idea'))();
  RealColumn get bpm => real().nullable()();
  TextColumn get camelotKey => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [AnalysisCache, TrackIdeas])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(trackIdeas);
            await customStatement('DROP TABLE IF EXISTS mashup_pairs');
          }
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'djneed.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
