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

@DataClassName('MashupPair')
class MashupPairs extends Table {
  @override
  String get tableName => 'mashup_pairs';

  TextColumn get id => text()();
  TextColumn get trackATitle => text()();
  TextColumn get trackAKey => text()();
  RealColumn get trackABpm => real()();
  TextColumn get trackBTitle => text()();
  TextColumn get trackBKey => text()();
  RealColumn get trackBBpm => real()();
  RealColumn get targetBpm => real().nullable()();
  RealColumn get pitchShiftSemitones => real()();
  RealColumn get pitchShiftCents => real()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [AnalysisCache, MashupPairs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'djneed.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
