// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AnalysisCacheTable extends AnalysisCache
    with TableInfo<$AnalysisCacheTable, AnalysisCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fileHashMeta = const VerificationMeta(
    'fileHash',
  );
  @override
  late final GeneratedColumn<String> fileHash = GeneratedColumn<String>(
    'file_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectedBpmMeta = const VerificationMeta(
    'detectedBpm',
  );
  @override
  late final GeneratedColumn<double> detectedBpm = GeneratedColumn<double>(
    'detected_bpm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bpmRangeMeta = const VerificationMeta(
    'bpmRange',
  );
  @override
  late final GeneratedColumn<String> bpmRange = GeneratedColumn<String>(
    'bpm_range',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasTempoDriftMeta = const VerificationMeta(
    'hasTempoDrift',
  );
  @override
  late final GeneratedColumn<bool> hasTempoDrift = GeneratedColumn<bool>(
    'has_tempo_drift',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_tempo_drift" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _energyBarsJsonMeta = const VerificationMeta(
    'energyBarsJson',
  );
  @override
  late final GeneratedColumn<String> energyBarsJson = GeneratedColumn<String>(
    'energy_bars_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _analyzedAtMeta = const VerificationMeta(
    'analyzedAt',
  );
  @override
  late final GeneratedColumn<int> analyzedAt = GeneratedColumn<int>(
    'analyzed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fileHash,
    fileName,
    durationMs,
    detectedBpm,
    confidence,
    bpmRange,
    hasTempoDrift,
    energyBarsJson,
    analyzedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('file_hash')) {
      context.handle(
        _fileHashMeta,
        fileHash.isAcceptableOrUnknown(data['file_hash']!, _fileHashMeta),
      );
    } else if (isInserting) {
      context.missing(_fileHashMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('detected_bpm')) {
      context.handle(
        _detectedBpmMeta,
        detectedBpm.isAcceptableOrUnknown(
          data['detected_bpm']!,
          _detectedBpmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_detectedBpmMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('bpm_range')) {
      context.handle(
        _bpmRangeMeta,
        bpmRange.isAcceptableOrUnknown(data['bpm_range']!, _bpmRangeMeta),
      );
    } else if (isInserting) {
      context.missing(_bpmRangeMeta);
    }
    if (data.containsKey('has_tempo_drift')) {
      context.handle(
        _hasTempoDriftMeta,
        hasTempoDrift.isAcceptableOrUnknown(
          data['has_tempo_drift']!,
          _hasTempoDriftMeta,
        ),
      );
    }
    if (data.containsKey('energy_bars_json')) {
      context.handle(
        _energyBarsJsonMeta,
        energyBarsJson.isAcceptableOrUnknown(
          data['energy_bars_json']!,
          _energyBarsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_energyBarsJsonMeta);
    }
    if (data.containsKey('analyzed_at')) {
      context.handle(
        _analyzedAtMeta,
        analyzedAt.isAcceptableOrUnknown(data['analyzed_at']!, _analyzedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_analyzedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fileHash};
  @override
  AnalysisCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisCacheEntry(
      fileHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_hash'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      detectedBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}detected_bpm'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      bpmRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bpm_range'],
      )!,
      hasTempoDrift: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_tempo_drift'],
      )!,
      energyBarsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}energy_bars_json'],
      )!,
      analyzedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}analyzed_at'],
      )!,
    );
  }

  @override
  $AnalysisCacheTable createAlias(String alias) {
    return $AnalysisCacheTable(attachedDatabase, alias);
  }
}

class AnalysisCacheEntry extends DataClass
    implements Insertable<AnalysisCacheEntry> {
  final String fileHash;
  final String fileName;
  final int durationMs;
  final double detectedBpm;
  final double confidence;
  final String bpmRange;
  final bool hasTempoDrift;
  final String energyBarsJson;
  final int analyzedAt;
  const AnalysisCacheEntry({
    required this.fileHash,
    required this.fileName,
    required this.durationMs,
    required this.detectedBpm,
    required this.confidence,
    required this.bpmRange,
    required this.hasTempoDrift,
    required this.energyBarsJson,
    required this.analyzedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['file_hash'] = Variable<String>(fileHash);
    map['file_name'] = Variable<String>(fileName);
    map['duration_ms'] = Variable<int>(durationMs);
    map['detected_bpm'] = Variable<double>(detectedBpm);
    map['confidence'] = Variable<double>(confidence);
    map['bpm_range'] = Variable<String>(bpmRange);
    map['has_tempo_drift'] = Variable<bool>(hasTempoDrift);
    map['energy_bars_json'] = Variable<String>(energyBarsJson);
    map['analyzed_at'] = Variable<int>(analyzedAt);
    return map;
  }

  AnalysisCacheCompanion toCompanion(bool nullToAbsent) {
    return AnalysisCacheCompanion(
      fileHash: Value(fileHash),
      fileName: Value(fileName),
      durationMs: Value(durationMs),
      detectedBpm: Value(detectedBpm),
      confidence: Value(confidence),
      bpmRange: Value(bpmRange),
      hasTempoDrift: Value(hasTempoDrift),
      energyBarsJson: Value(energyBarsJson),
      analyzedAt: Value(analyzedAt),
    );
  }

  factory AnalysisCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisCacheEntry(
      fileHash: serializer.fromJson<String>(json['fileHash']),
      fileName: serializer.fromJson<String>(json['fileName']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      detectedBpm: serializer.fromJson<double>(json['detectedBpm']),
      confidence: serializer.fromJson<double>(json['confidence']),
      bpmRange: serializer.fromJson<String>(json['bpmRange']),
      hasTempoDrift: serializer.fromJson<bool>(json['hasTempoDrift']),
      energyBarsJson: serializer.fromJson<String>(json['energyBarsJson']),
      analyzedAt: serializer.fromJson<int>(json['analyzedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fileHash': serializer.toJson<String>(fileHash),
      'fileName': serializer.toJson<String>(fileName),
      'durationMs': serializer.toJson<int>(durationMs),
      'detectedBpm': serializer.toJson<double>(detectedBpm),
      'confidence': serializer.toJson<double>(confidence),
      'bpmRange': serializer.toJson<String>(bpmRange),
      'hasTempoDrift': serializer.toJson<bool>(hasTempoDrift),
      'energyBarsJson': serializer.toJson<String>(energyBarsJson),
      'analyzedAt': serializer.toJson<int>(analyzedAt),
    };
  }

  AnalysisCacheEntry copyWith({
    String? fileHash,
    String? fileName,
    int? durationMs,
    double? detectedBpm,
    double? confidence,
    String? bpmRange,
    bool? hasTempoDrift,
    String? energyBarsJson,
    int? analyzedAt,
  }) => AnalysisCacheEntry(
    fileHash: fileHash ?? this.fileHash,
    fileName: fileName ?? this.fileName,
    durationMs: durationMs ?? this.durationMs,
    detectedBpm: detectedBpm ?? this.detectedBpm,
    confidence: confidence ?? this.confidence,
    bpmRange: bpmRange ?? this.bpmRange,
    hasTempoDrift: hasTempoDrift ?? this.hasTempoDrift,
    energyBarsJson: energyBarsJson ?? this.energyBarsJson,
    analyzedAt: analyzedAt ?? this.analyzedAt,
  );
  AnalysisCacheEntry copyWithCompanion(AnalysisCacheCompanion data) {
    return AnalysisCacheEntry(
      fileHash: data.fileHash.present ? data.fileHash.value : this.fileHash,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      detectedBpm: data.detectedBpm.present
          ? data.detectedBpm.value
          : this.detectedBpm,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      bpmRange: data.bpmRange.present ? data.bpmRange.value : this.bpmRange,
      hasTempoDrift: data.hasTempoDrift.present
          ? data.hasTempoDrift.value
          : this.hasTempoDrift,
      energyBarsJson: data.energyBarsJson.present
          ? data.energyBarsJson.value
          : this.energyBarsJson,
      analyzedAt: data.analyzedAt.present
          ? data.analyzedAt.value
          : this.analyzedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisCacheEntry(')
          ..write('fileHash: $fileHash, ')
          ..write('fileName: $fileName, ')
          ..write('durationMs: $durationMs, ')
          ..write('detectedBpm: $detectedBpm, ')
          ..write('confidence: $confidence, ')
          ..write('bpmRange: $bpmRange, ')
          ..write('hasTempoDrift: $hasTempoDrift, ')
          ..write('energyBarsJson: $energyBarsJson, ')
          ..write('analyzedAt: $analyzedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    fileHash,
    fileName,
    durationMs,
    detectedBpm,
    confidence,
    bpmRange,
    hasTempoDrift,
    energyBarsJson,
    analyzedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisCacheEntry &&
          other.fileHash == this.fileHash &&
          other.fileName == this.fileName &&
          other.durationMs == this.durationMs &&
          other.detectedBpm == this.detectedBpm &&
          other.confidence == this.confidence &&
          other.bpmRange == this.bpmRange &&
          other.hasTempoDrift == this.hasTempoDrift &&
          other.energyBarsJson == this.energyBarsJson &&
          other.analyzedAt == this.analyzedAt);
}

class AnalysisCacheCompanion extends UpdateCompanion<AnalysisCacheEntry> {
  final Value<String> fileHash;
  final Value<String> fileName;
  final Value<int> durationMs;
  final Value<double> detectedBpm;
  final Value<double> confidence;
  final Value<String> bpmRange;
  final Value<bool> hasTempoDrift;
  final Value<String> energyBarsJson;
  final Value<int> analyzedAt;
  final Value<int> rowid;
  const AnalysisCacheCompanion({
    this.fileHash = const Value.absent(),
    this.fileName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.detectedBpm = const Value.absent(),
    this.confidence = const Value.absent(),
    this.bpmRange = const Value.absent(),
    this.hasTempoDrift = const Value.absent(),
    this.energyBarsJson = const Value.absent(),
    this.analyzedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnalysisCacheCompanion.insert({
    required String fileHash,
    required String fileName,
    required int durationMs,
    required double detectedBpm,
    required double confidence,
    required String bpmRange,
    this.hasTempoDrift = const Value.absent(),
    required String energyBarsJson,
    required int analyzedAt,
    this.rowid = const Value.absent(),
  }) : fileHash = Value(fileHash),
       fileName = Value(fileName),
       durationMs = Value(durationMs),
       detectedBpm = Value(detectedBpm),
       confidence = Value(confidence),
       bpmRange = Value(bpmRange),
       energyBarsJson = Value(energyBarsJson),
       analyzedAt = Value(analyzedAt);
  static Insertable<AnalysisCacheEntry> custom({
    Expression<String>? fileHash,
    Expression<String>? fileName,
    Expression<int>? durationMs,
    Expression<double>? detectedBpm,
    Expression<double>? confidence,
    Expression<String>? bpmRange,
    Expression<bool>? hasTempoDrift,
    Expression<String>? energyBarsJson,
    Expression<int>? analyzedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fileHash != null) 'file_hash': fileHash,
      if (fileName != null) 'file_name': fileName,
      if (durationMs != null) 'duration_ms': durationMs,
      if (detectedBpm != null) 'detected_bpm': detectedBpm,
      if (confidence != null) 'confidence': confidence,
      if (bpmRange != null) 'bpm_range': bpmRange,
      if (hasTempoDrift != null) 'has_tempo_drift': hasTempoDrift,
      if (energyBarsJson != null) 'energy_bars_json': energyBarsJson,
      if (analyzedAt != null) 'analyzed_at': analyzedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnalysisCacheCompanion copyWith({
    Value<String>? fileHash,
    Value<String>? fileName,
    Value<int>? durationMs,
    Value<double>? detectedBpm,
    Value<double>? confidence,
    Value<String>? bpmRange,
    Value<bool>? hasTempoDrift,
    Value<String>? energyBarsJson,
    Value<int>? analyzedAt,
    Value<int>? rowid,
  }) {
    return AnalysisCacheCompanion(
      fileHash: fileHash ?? this.fileHash,
      fileName: fileName ?? this.fileName,
      durationMs: durationMs ?? this.durationMs,
      detectedBpm: detectedBpm ?? this.detectedBpm,
      confidence: confidence ?? this.confidence,
      bpmRange: bpmRange ?? this.bpmRange,
      hasTempoDrift: hasTempoDrift ?? this.hasTempoDrift,
      energyBarsJson: energyBarsJson ?? this.energyBarsJson,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fileHash.present) {
      map['file_hash'] = Variable<String>(fileHash.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (detectedBpm.present) {
      map['detected_bpm'] = Variable<double>(detectedBpm.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (bpmRange.present) {
      map['bpm_range'] = Variable<String>(bpmRange.value);
    }
    if (hasTempoDrift.present) {
      map['has_tempo_drift'] = Variable<bool>(hasTempoDrift.value);
    }
    if (energyBarsJson.present) {
      map['energy_bars_json'] = Variable<String>(energyBarsJson.value);
    }
    if (analyzedAt.present) {
      map['analyzed_at'] = Variable<int>(analyzedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisCacheCompanion(')
          ..write('fileHash: $fileHash, ')
          ..write('fileName: $fileName, ')
          ..write('durationMs: $durationMs, ')
          ..write('detectedBpm: $detectedBpm, ')
          ..write('confidence: $confidence, ')
          ..write('bpmRange: $bpmRange, ')
          ..write('hasTempoDrift: $hasTempoDrift, ')
          ..write('energyBarsJson: $energyBarsJson, ')
          ..write('analyzedAt: $analyzedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackIdeasTable extends TrackIdeas
    with TableInfo<$TrackIdeasTable, TrackIdea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackIdeasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Idea'),
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<double> bpm = GeneratedColumn<double>(
    'bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _camelotKeyMeta = const VerificationMeta(
    'camelotKey',
  );
  @override
  late final GeneratedColumn<String> camelotKey = GeneratedColumn<String>(
    'camelot_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  @override
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    artist,
    tag,
    bpm,
    camelotKey,
    notes,
    isDone,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_ideas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackIdea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    }
    if (data.containsKey('camelot_key')) {
      context.handle(
        _camelotKeyMeta,
        camelotKey.isAcceptableOrUnknown(data['camelot_key']!, _camelotKeyMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackIdea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackIdea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bpm'],
      ),
      camelotKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}camelot_key'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TrackIdeasTable createAlias(String alias) {
    return $TrackIdeasTable(attachedDatabase, alias);
  }
}

class TrackIdea extends DataClass implements Insertable<TrackIdea> {
  final String id;
  final String title;
  final String artist;
  final String tag;
  final double? bpm;
  final String? camelotKey;
  final String notes;
  final bool isDone;
  final int createdAt;
  const TrackIdea({
    required this.id,
    required this.title,
    required this.artist,
    required this.tag,
    this.bpm,
    this.camelotKey,
    required this.notes,
    required this.isDone,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['tag'] = Variable<String>(tag);
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<double>(bpm);
    }
    if (!nullToAbsent || camelotKey != null) {
      map['camelot_key'] = Variable<String>(camelotKey);
    }
    map['notes'] = Variable<String>(notes);
    map['is_done'] = Variable<bool>(isDone);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TrackIdeasCompanion toCompanion(bool nullToAbsent) {
    return TrackIdeasCompanion(
      id: Value(id),
      title: Value(title),
      artist: Value(artist),
      tag: Value(tag),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      camelotKey: camelotKey == null && nullToAbsent
          ? const Value.absent()
          : Value(camelotKey),
      notes: Value(notes),
      isDone: Value(isDone),
      createdAt: Value(createdAt),
    );
  }

  factory TrackIdea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackIdea(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      tag: serializer.fromJson<String>(json['tag']),
      bpm: serializer.fromJson<double?>(json['bpm']),
      camelotKey: serializer.fromJson<String?>(json['camelotKey']),
      notes: serializer.fromJson<String>(json['notes']),
      isDone: serializer.fromJson<bool>(json['isDone']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'tag': serializer.toJson<String>(tag),
      'bpm': serializer.toJson<double?>(bpm),
      'camelotKey': serializer.toJson<String?>(camelotKey),
      'notes': serializer.toJson<String>(notes),
      'isDone': serializer.toJson<bool>(isDone),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TrackIdea copyWith({
    String? id,
    String? title,
    String? artist,
    String? tag,
    Value<double?> bpm = const Value.absent(),
    Value<String?> camelotKey = const Value.absent(),
    String? notes,
    bool? isDone,
    int? createdAt,
  }) => TrackIdea(
    id: id ?? this.id,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    tag: tag ?? this.tag,
    bpm: bpm.present ? bpm.value : this.bpm,
    camelotKey: camelotKey.present ? camelotKey.value : this.camelotKey,
    notes: notes ?? this.notes,
    isDone: isDone ?? this.isDone,
    createdAt: createdAt ?? this.createdAt,
  );
  TrackIdea copyWithCompanion(TrackIdeasCompanion data) {
    return TrackIdea(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      tag: data.tag.present ? data.tag.value : this.tag,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      camelotKey: data.camelotKey.present
          ? data.camelotKey.value
          : this.camelotKey,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackIdea(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('tag: $tag, ')
          ..write('bpm: $bpm, ')
          ..write('camelotKey: $camelotKey, ')
          ..write('notes: $notes, ')
          ..write('isDone: $isDone, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artist,
    tag,
    bpm,
    camelotKey,
    notes,
    isDone,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackIdea &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.tag == this.tag &&
          other.bpm == this.bpm &&
          other.camelotKey == this.camelotKey &&
          other.notes == this.notes &&
          other.isDone == this.isDone &&
          other.createdAt == this.createdAt);
}

class TrackIdeasCompanion extends UpdateCompanion<TrackIdea> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> tag;
  final Value<double?> bpm;
  final Value<String?> camelotKey;
  final Value<String> notes;
  final Value<bool> isDone;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TrackIdeasCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.tag = const Value.absent(),
    this.bpm = const Value.absent(),
    this.camelotKey = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackIdeasCompanion.insert({
    required String id,
    required String title,
    this.artist = const Value.absent(),
    this.tag = const Value.absent(),
    this.bpm = const Value.absent(),
    this.camelotKey = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDone = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<TrackIdea> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? tag,
    Expression<double>? bpm,
    Expression<String>? camelotKey,
    Expression<String>? notes,
    Expression<bool>? isDone,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (tag != null) 'tag': tag,
      if (bpm != null) 'bpm': bpm,
      if (camelotKey != null) 'camelot_key': camelotKey,
      if (notes != null) 'notes': notes,
      if (isDone != null) 'is_done': isDone,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackIdeasCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? tag,
    Value<double?>? bpm,
    Value<String?>? camelotKey,
    Value<String>? notes,
    Value<bool>? isDone,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TrackIdeasCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      tag: tag ?? this.tag,
      bpm: bpm ?? this.bpm,
      camelotKey: camelotKey ?? this.camelotKey,
      notes: notes ?? this.notes,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<double>(bpm.value);
    }
    if (camelotKey.present) {
      map['camelot_key'] = Variable<String>(camelotKey.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackIdeasCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('tag: $tag, ')
          ..write('bpm: $bpm, ')
          ..write('camelotKey: $camelotKey, ')
          ..write('notes: $notes, ')
          ..write('isDone: $isDone, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AnalysisCacheTable analysisCache = $AnalysisCacheTable(this);
  late final $TrackIdeasTable trackIdeas = $TrackIdeasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    analysisCache,
    trackIdeas,
  ];
}

typedef $$AnalysisCacheTableCreateCompanionBuilder =
    AnalysisCacheCompanion Function({
      required String fileHash,
      required String fileName,
      required int durationMs,
      required double detectedBpm,
      required double confidence,
      required String bpmRange,
      Value<bool> hasTempoDrift,
      required String energyBarsJson,
      required int analyzedAt,
      Value<int> rowid,
    });
typedef $$AnalysisCacheTableUpdateCompanionBuilder =
    AnalysisCacheCompanion Function({
      Value<String> fileHash,
      Value<String> fileName,
      Value<int> durationMs,
      Value<double> detectedBpm,
      Value<double> confidence,
      Value<String> bpmRange,
      Value<bool> hasTempoDrift,
      Value<String> energyBarsJson,
      Value<int> analyzedAt,
      Value<int> rowid,
    });

class $$AnalysisCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisCacheTable> {
  $$AnalysisCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get detectedBpm => $composableBuilder(
    column: $table.detectedBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bpmRange => $composableBuilder(
    column: $table.bpmRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTempoDrift => $composableBuilder(
    column: $table.hasTempoDrift,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get energyBarsJson => $composableBuilder(
    column: $table.energyBarsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnalysisCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisCacheTable> {
  $$AnalysisCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get detectedBpm => $composableBuilder(
    column: $table.detectedBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bpmRange => $composableBuilder(
    column: $table.bpmRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTempoDrift => $composableBuilder(
    column: $table.hasTempoDrift,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energyBarsJson => $composableBuilder(
    column: $table.energyBarsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnalysisCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisCacheTable> {
  $$AnalysisCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fileHash =>
      $composableBuilder(column: $table.fileHash, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get detectedBpm => $composableBuilder(
    column: $table.detectedBpm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bpmRange =>
      $composableBuilder(column: $table.bpmRange, builder: (column) => column);

  GeneratedColumn<bool> get hasTempoDrift => $composableBuilder(
    column: $table.hasTempoDrift,
    builder: (column) => column,
  );

  GeneratedColumn<String> get energyBarsJson => $composableBuilder(
    column: $table.energyBarsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => column,
  );
}

class $$AnalysisCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisCacheTable,
          AnalysisCacheEntry,
          $$AnalysisCacheTableFilterComposer,
          $$AnalysisCacheTableOrderingComposer,
          $$AnalysisCacheTableAnnotationComposer,
          $$AnalysisCacheTableCreateCompanionBuilder,
          $$AnalysisCacheTableUpdateCompanionBuilder,
          (
            AnalysisCacheEntry,
            BaseReferences<
              _$AppDatabase,
              $AnalysisCacheTable,
              AnalysisCacheEntry
            >,
          ),
          AnalysisCacheEntry,
          PrefetchHooks Function()
        > {
  $$AnalysisCacheTableTableManager(_$AppDatabase db, $AnalysisCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fileHash = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> detectedBpm = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> bpmRange = const Value.absent(),
                Value<bool> hasTempoDrift = const Value.absent(),
                Value<String> energyBarsJson = const Value.absent(),
                Value<int> analyzedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnalysisCacheCompanion(
                fileHash: fileHash,
                fileName: fileName,
                durationMs: durationMs,
                detectedBpm: detectedBpm,
                confidence: confidence,
                bpmRange: bpmRange,
                hasTempoDrift: hasTempoDrift,
                energyBarsJson: energyBarsJson,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fileHash,
                required String fileName,
                required int durationMs,
                required double detectedBpm,
                required double confidence,
                required String bpmRange,
                Value<bool> hasTempoDrift = const Value.absent(),
                required String energyBarsJson,
                required int analyzedAt,
                Value<int> rowid = const Value.absent(),
              }) => AnalysisCacheCompanion.insert(
                fileHash: fileHash,
                fileName: fileName,
                durationMs: durationMs,
                detectedBpm: detectedBpm,
                confidence: confidence,
                bpmRange: bpmRange,
                hasTempoDrift: hasTempoDrift,
                energyBarsJson: energyBarsJson,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnalysisCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisCacheTable,
      AnalysisCacheEntry,
      $$AnalysisCacheTableFilterComposer,
      $$AnalysisCacheTableOrderingComposer,
      $$AnalysisCacheTableAnnotationComposer,
      $$AnalysisCacheTableCreateCompanionBuilder,
      $$AnalysisCacheTableUpdateCompanionBuilder,
      (
        AnalysisCacheEntry,
        BaseReferences<_$AppDatabase, $AnalysisCacheTable, AnalysisCacheEntry>,
      ),
      AnalysisCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$TrackIdeasTableCreateCompanionBuilder =
    TrackIdeasCompanion Function({
      required String id,
      required String title,
      Value<String> artist,
      Value<String> tag,
      Value<double?> bpm,
      Value<String?> camelotKey,
      Value<String> notes,
      Value<bool> isDone,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$TrackIdeasTableUpdateCompanionBuilder =
    TrackIdeasCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> artist,
      Value<String> tag,
      Value<double?> bpm,
      Value<String?> camelotKey,
      Value<String> notes,
      Value<bool> isDone,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$TrackIdeasTableFilterComposer
    extends Composer<_$AppDatabase, $TrackIdeasTable> {
  $$TrackIdeasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get camelotKey => $composableBuilder(
    column: $table.camelotKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackIdeasTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackIdeasTable> {
  $$TrackIdeasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get camelotKey => $composableBuilder(
    column: $table.camelotKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackIdeasTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackIdeasTable> {
  $$TrackIdeasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<double> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumn<String> get camelotKey => $composableBuilder(
    column: $table.camelotKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TrackIdeasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackIdeasTable,
          TrackIdea,
          $$TrackIdeasTableFilterComposer,
          $$TrackIdeasTableOrderingComposer,
          $$TrackIdeasTableAnnotationComposer,
          $$TrackIdeasTableCreateCompanionBuilder,
          $$TrackIdeasTableUpdateCompanionBuilder,
          (
            TrackIdea,
            BaseReferences<_$AppDatabase, $TrackIdeasTable, TrackIdea>,
          ),
          TrackIdea,
          PrefetchHooks Function()
        > {
  $$TrackIdeasTableTableManager(_$AppDatabase db, $TrackIdeasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackIdeasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackIdeasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackIdeasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<String?> camelotKey = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackIdeasCompanion(
                id: id,
                title: title,
                artist: artist,
                tag: tag,
                bpm: bpm,
                camelotKey: camelotKey,
                notes: notes,
                isDone: isDone,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> artist = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<String?> camelotKey = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackIdeasCompanion.insert(
                id: id,
                title: title,
                artist: artist,
                tag: tag,
                bpm: bpm,
                camelotKey: camelotKey,
                notes: notes,
                isDone: isDone,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackIdeasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackIdeasTable,
      TrackIdea,
      $$TrackIdeasTableFilterComposer,
      $$TrackIdeasTableOrderingComposer,
      $$TrackIdeasTableAnnotationComposer,
      $$TrackIdeasTableCreateCompanionBuilder,
      $$TrackIdeasTableUpdateCompanionBuilder,
      (TrackIdea, BaseReferences<_$AppDatabase, $TrackIdeasTable, TrackIdea>),
      TrackIdea,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AnalysisCacheTableTableManager get analysisCache =>
      $$AnalysisCacheTableTableManager(_db, _db.analysisCache);
  $$TrackIdeasTableTableManager get trackIdeas =>
      $$TrackIdeasTableTableManager(_db, _db.trackIdeas);
}
