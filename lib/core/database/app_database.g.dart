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

class $MashupPairsTable extends MashupPairs
    with TableInfo<$MashupPairsTable, MashupPair> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MashupPairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackATitleMeta = const VerificationMeta(
    'trackATitle',
  );
  @override
  late final GeneratedColumn<String> trackATitle = GeneratedColumn<String>(
    'track_a_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackAKeyMeta = const VerificationMeta(
    'trackAKey',
  );
  @override
  late final GeneratedColumn<String> trackAKey = GeneratedColumn<String>(
    'track_a_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackABpmMeta = const VerificationMeta(
    'trackABpm',
  );
  @override
  late final GeneratedColumn<double> trackABpm = GeneratedColumn<double>(
    'track_a_bpm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackBTitleMeta = const VerificationMeta(
    'trackBTitle',
  );
  @override
  late final GeneratedColumn<String> trackBTitle = GeneratedColumn<String>(
    'track_b_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackBKeyMeta = const VerificationMeta(
    'trackBKey',
  );
  @override
  late final GeneratedColumn<String> trackBKey = GeneratedColumn<String>(
    'track_b_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackBBpmMeta = const VerificationMeta(
    'trackBBpm',
  );
  @override
  late final GeneratedColumn<double> trackBBpm = GeneratedColumn<double>(
    'track_b_bpm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetBpmMeta = const VerificationMeta(
    'targetBpm',
  );
  @override
  late final GeneratedColumn<double> targetBpm = GeneratedColumn<double>(
    'target_bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pitchShiftSemitonesMeta =
      const VerificationMeta('pitchShiftSemitones');
  @override
  late final GeneratedColumn<double> pitchShiftSemitones =
      GeneratedColumn<double>(
        'pitch_shift_semitones',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _pitchShiftCentsMeta = const VerificationMeta(
    'pitchShiftCents',
  );
  @override
  late final GeneratedColumn<double> pitchShiftCents = GeneratedColumn<double>(
    'pitch_shift_cents',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
    trackATitle,
    trackAKey,
    trackABpm,
    trackBTitle,
    trackBKey,
    trackBBpm,
    targetBpm,
    pitchShiftSemitones,
    pitchShiftCents,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mashup_pairs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MashupPair> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('track_a_title')) {
      context.handle(
        _trackATitleMeta,
        trackATitle.isAcceptableOrUnknown(
          data['track_a_title']!,
          _trackATitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackATitleMeta);
    }
    if (data.containsKey('track_a_key')) {
      context.handle(
        _trackAKeyMeta,
        trackAKey.isAcceptableOrUnknown(data['track_a_key']!, _trackAKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_trackAKeyMeta);
    }
    if (data.containsKey('track_a_bpm')) {
      context.handle(
        _trackABpmMeta,
        trackABpm.isAcceptableOrUnknown(data['track_a_bpm']!, _trackABpmMeta),
      );
    } else if (isInserting) {
      context.missing(_trackABpmMeta);
    }
    if (data.containsKey('track_b_title')) {
      context.handle(
        _trackBTitleMeta,
        trackBTitle.isAcceptableOrUnknown(
          data['track_b_title']!,
          _trackBTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackBTitleMeta);
    }
    if (data.containsKey('track_b_key')) {
      context.handle(
        _trackBKeyMeta,
        trackBKey.isAcceptableOrUnknown(data['track_b_key']!, _trackBKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_trackBKeyMeta);
    }
    if (data.containsKey('track_b_bpm')) {
      context.handle(
        _trackBBpmMeta,
        trackBBpm.isAcceptableOrUnknown(data['track_b_bpm']!, _trackBBpmMeta),
      );
    } else if (isInserting) {
      context.missing(_trackBBpmMeta);
    }
    if (data.containsKey('target_bpm')) {
      context.handle(
        _targetBpmMeta,
        targetBpm.isAcceptableOrUnknown(data['target_bpm']!, _targetBpmMeta),
      );
    }
    if (data.containsKey('pitch_shift_semitones')) {
      context.handle(
        _pitchShiftSemitonesMeta,
        pitchShiftSemitones.isAcceptableOrUnknown(
          data['pitch_shift_semitones']!,
          _pitchShiftSemitonesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pitchShiftSemitonesMeta);
    }
    if (data.containsKey('pitch_shift_cents')) {
      context.handle(
        _pitchShiftCentsMeta,
        pitchShiftCents.isAcceptableOrUnknown(
          data['pitch_shift_cents']!,
          _pitchShiftCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pitchShiftCentsMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  MashupPair map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MashupPair(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trackATitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_a_title'],
      )!,
      trackAKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_a_key'],
      )!,
      trackABpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}track_a_bpm'],
      )!,
      trackBTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_b_title'],
      )!,
      trackBKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_b_key'],
      )!,
      trackBBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}track_b_bpm'],
      )!,
      targetBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_bpm'],
      ),
      pitchShiftSemitones: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pitch_shift_semitones'],
      )!,
      pitchShiftCents: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pitch_shift_cents'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MashupPairsTable createAlias(String alias) {
    return $MashupPairsTable(attachedDatabase, alias);
  }
}

class MashupPair extends DataClass implements Insertable<MashupPair> {
  final String id;
  final String trackATitle;
  final String trackAKey;
  final double trackABpm;
  final String trackBTitle;
  final String trackBKey;
  final double trackBBpm;
  final double? targetBpm;
  final double pitchShiftSemitones;
  final double pitchShiftCents;
  final String notes;
  final int createdAt;
  const MashupPair({
    required this.id,
    required this.trackATitle,
    required this.trackAKey,
    required this.trackABpm,
    required this.trackBTitle,
    required this.trackBKey,
    required this.trackBBpm,
    this.targetBpm,
    required this.pitchShiftSemitones,
    required this.pitchShiftCents,
    required this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['track_a_title'] = Variable<String>(trackATitle);
    map['track_a_key'] = Variable<String>(trackAKey);
    map['track_a_bpm'] = Variable<double>(trackABpm);
    map['track_b_title'] = Variable<String>(trackBTitle);
    map['track_b_key'] = Variable<String>(trackBKey);
    map['track_b_bpm'] = Variable<double>(trackBBpm);
    if (!nullToAbsent || targetBpm != null) {
      map['target_bpm'] = Variable<double>(targetBpm);
    }
    map['pitch_shift_semitones'] = Variable<double>(pitchShiftSemitones);
    map['pitch_shift_cents'] = Variable<double>(pitchShiftCents);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MashupPairsCompanion toCompanion(bool nullToAbsent) {
    return MashupPairsCompanion(
      id: Value(id),
      trackATitle: Value(trackATitle),
      trackAKey: Value(trackAKey),
      trackABpm: Value(trackABpm),
      trackBTitle: Value(trackBTitle),
      trackBKey: Value(trackBKey),
      trackBBpm: Value(trackBBpm),
      targetBpm: targetBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(targetBpm),
      pitchShiftSemitones: Value(pitchShiftSemitones),
      pitchShiftCents: Value(pitchShiftCents),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory MashupPair.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MashupPair(
      id: serializer.fromJson<String>(json['id']),
      trackATitle: serializer.fromJson<String>(json['trackATitle']),
      trackAKey: serializer.fromJson<String>(json['trackAKey']),
      trackABpm: serializer.fromJson<double>(json['trackABpm']),
      trackBTitle: serializer.fromJson<String>(json['trackBTitle']),
      trackBKey: serializer.fromJson<String>(json['trackBKey']),
      trackBBpm: serializer.fromJson<double>(json['trackBBpm']),
      targetBpm: serializer.fromJson<double?>(json['targetBpm']),
      pitchShiftSemitones: serializer.fromJson<double>(
        json['pitchShiftSemitones'],
      ),
      pitchShiftCents: serializer.fromJson<double>(json['pitchShiftCents']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trackATitle': serializer.toJson<String>(trackATitle),
      'trackAKey': serializer.toJson<String>(trackAKey),
      'trackABpm': serializer.toJson<double>(trackABpm),
      'trackBTitle': serializer.toJson<String>(trackBTitle),
      'trackBKey': serializer.toJson<String>(trackBKey),
      'trackBBpm': serializer.toJson<double>(trackBBpm),
      'targetBpm': serializer.toJson<double?>(targetBpm),
      'pitchShiftSemitones': serializer.toJson<double>(pitchShiftSemitones),
      'pitchShiftCents': serializer.toJson<double>(pitchShiftCents),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MashupPair copyWith({
    String? id,
    String? trackATitle,
    String? trackAKey,
    double? trackABpm,
    String? trackBTitle,
    String? trackBKey,
    double? trackBBpm,
    Value<double?> targetBpm = const Value.absent(),
    double? pitchShiftSemitones,
    double? pitchShiftCents,
    String? notes,
    int? createdAt,
  }) => MashupPair(
    id: id ?? this.id,
    trackATitle: trackATitle ?? this.trackATitle,
    trackAKey: trackAKey ?? this.trackAKey,
    trackABpm: trackABpm ?? this.trackABpm,
    trackBTitle: trackBTitle ?? this.trackBTitle,
    trackBKey: trackBKey ?? this.trackBKey,
    trackBBpm: trackBBpm ?? this.trackBBpm,
    targetBpm: targetBpm.present ? targetBpm.value : this.targetBpm,
    pitchShiftSemitones: pitchShiftSemitones ?? this.pitchShiftSemitones,
    pitchShiftCents: pitchShiftCents ?? this.pitchShiftCents,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  MashupPair copyWithCompanion(MashupPairsCompanion data) {
    return MashupPair(
      id: data.id.present ? data.id.value : this.id,
      trackATitle: data.trackATitle.present
          ? data.trackATitle.value
          : this.trackATitle,
      trackAKey: data.trackAKey.present ? data.trackAKey.value : this.trackAKey,
      trackABpm: data.trackABpm.present ? data.trackABpm.value : this.trackABpm,
      trackBTitle: data.trackBTitle.present
          ? data.trackBTitle.value
          : this.trackBTitle,
      trackBKey: data.trackBKey.present ? data.trackBKey.value : this.trackBKey,
      trackBBpm: data.trackBBpm.present ? data.trackBBpm.value : this.trackBBpm,
      targetBpm: data.targetBpm.present ? data.targetBpm.value : this.targetBpm,
      pitchShiftSemitones: data.pitchShiftSemitones.present
          ? data.pitchShiftSemitones.value
          : this.pitchShiftSemitones,
      pitchShiftCents: data.pitchShiftCents.present
          ? data.pitchShiftCents.value
          : this.pitchShiftCents,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MashupPair(')
          ..write('id: $id, ')
          ..write('trackATitle: $trackATitle, ')
          ..write('trackAKey: $trackAKey, ')
          ..write('trackABpm: $trackABpm, ')
          ..write('trackBTitle: $trackBTitle, ')
          ..write('trackBKey: $trackBKey, ')
          ..write('trackBBpm: $trackBBpm, ')
          ..write('targetBpm: $targetBpm, ')
          ..write('pitchShiftSemitones: $pitchShiftSemitones, ')
          ..write('pitchShiftCents: $pitchShiftCents, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackATitle,
    trackAKey,
    trackABpm,
    trackBTitle,
    trackBKey,
    trackBBpm,
    targetBpm,
    pitchShiftSemitones,
    pitchShiftCents,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MashupPair &&
          other.id == this.id &&
          other.trackATitle == this.trackATitle &&
          other.trackAKey == this.trackAKey &&
          other.trackABpm == this.trackABpm &&
          other.trackBTitle == this.trackBTitle &&
          other.trackBKey == this.trackBKey &&
          other.trackBBpm == this.trackBBpm &&
          other.targetBpm == this.targetBpm &&
          other.pitchShiftSemitones == this.pitchShiftSemitones &&
          other.pitchShiftCents == this.pitchShiftCents &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class MashupPairsCompanion extends UpdateCompanion<MashupPair> {
  final Value<String> id;
  final Value<String> trackATitle;
  final Value<String> trackAKey;
  final Value<double> trackABpm;
  final Value<String> trackBTitle;
  final Value<String> trackBKey;
  final Value<double> trackBBpm;
  final Value<double?> targetBpm;
  final Value<double> pitchShiftSemitones;
  final Value<double> pitchShiftCents;
  final Value<String> notes;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MashupPairsCompanion({
    this.id = const Value.absent(),
    this.trackATitle = const Value.absent(),
    this.trackAKey = const Value.absent(),
    this.trackABpm = const Value.absent(),
    this.trackBTitle = const Value.absent(),
    this.trackBKey = const Value.absent(),
    this.trackBBpm = const Value.absent(),
    this.targetBpm = const Value.absent(),
    this.pitchShiftSemitones = const Value.absent(),
    this.pitchShiftCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MashupPairsCompanion.insert({
    required String id,
    required String trackATitle,
    required String trackAKey,
    required double trackABpm,
    required String trackBTitle,
    required String trackBKey,
    required double trackBBpm,
    this.targetBpm = const Value.absent(),
    required double pitchShiftSemitones,
    required double pitchShiftCents,
    this.notes = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trackATitle = Value(trackATitle),
       trackAKey = Value(trackAKey),
       trackABpm = Value(trackABpm),
       trackBTitle = Value(trackBTitle),
       trackBKey = Value(trackBKey),
       trackBBpm = Value(trackBBpm),
       pitchShiftSemitones = Value(pitchShiftSemitones),
       pitchShiftCents = Value(pitchShiftCents),
       createdAt = Value(createdAt);
  static Insertable<MashupPair> custom({
    Expression<String>? id,
    Expression<String>? trackATitle,
    Expression<String>? trackAKey,
    Expression<double>? trackABpm,
    Expression<String>? trackBTitle,
    Expression<String>? trackBKey,
    Expression<double>? trackBBpm,
    Expression<double>? targetBpm,
    Expression<double>? pitchShiftSemitones,
    Expression<double>? pitchShiftCents,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackATitle != null) 'track_a_title': trackATitle,
      if (trackAKey != null) 'track_a_key': trackAKey,
      if (trackABpm != null) 'track_a_bpm': trackABpm,
      if (trackBTitle != null) 'track_b_title': trackBTitle,
      if (trackBKey != null) 'track_b_key': trackBKey,
      if (trackBBpm != null) 'track_b_bpm': trackBBpm,
      if (targetBpm != null) 'target_bpm': targetBpm,
      if (pitchShiftSemitones != null)
        'pitch_shift_semitones': pitchShiftSemitones,
      if (pitchShiftCents != null) 'pitch_shift_cents': pitchShiftCents,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MashupPairsCompanion copyWith({
    Value<String>? id,
    Value<String>? trackATitle,
    Value<String>? trackAKey,
    Value<double>? trackABpm,
    Value<String>? trackBTitle,
    Value<String>? trackBKey,
    Value<double>? trackBBpm,
    Value<double?>? targetBpm,
    Value<double>? pitchShiftSemitones,
    Value<double>? pitchShiftCents,
    Value<String>? notes,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MashupPairsCompanion(
      id: id ?? this.id,
      trackATitle: trackATitle ?? this.trackATitle,
      trackAKey: trackAKey ?? this.trackAKey,
      trackABpm: trackABpm ?? this.trackABpm,
      trackBTitle: trackBTitle ?? this.trackBTitle,
      trackBKey: trackBKey ?? this.trackBKey,
      trackBBpm: trackBBpm ?? this.trackBBpm,
      targetBpm: targetBpm ?? this.targetBpm,
      pitchShiftSemitones: pitchShiftSemitones ?? this.pitchShiftSemitones,
      pitchShiftCents: pitchShiftCents ?? this.pitchShiftCents,
      notes: notes ?? this.notes,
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
    if (trackATitle.present) {
      map['track_a_title'] = Variable<String>(trackATitle.value);
    }
    if (trackAKey.present) {
      map['track_a_key'] = Variable<String>(trackAKey.value);
    }
    if (trackABpm.present) {
      map['track_a_bpm'] = Variable<double>(trackABpm.value);
    }
    if (trackBTitle.present) {
      map['track_b_title'] = Variable<String>(trackBTitle.value);
    }
    if (trackBKey.present) {
      map['track_b_key'] = Variable<String>(trackBKey.value);
    }
    if (trackBBpm.present) {
      map['track_b_bpm'] = Variable<double>(trackBBpm.value);
    }
    if (targetBpm.present) {
      map['target_bpm'] = Variable<double>(targetBpm.value);
    }
    if (pitchShiftSemitones.present) {
      map['pitch_shift_semitones'] = Variable<double>(
        pitchShiftSemitones.value,
      );
    }
    if (pitchShiftCents.present) {
      map['pitch_shift_cents'] = Variable<double>(pitchShiftCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('MashupPairsCompanion(')
          ..write('id: $id, ')
          ..write('trackATitle: $trackATitle, ')
          ..write('trackAKey: $trackAKey, ')
          ..write('trackABpm: $trackABpm, ')
          ..write('trackBTitle: $trackBTitle, ')
          ..write('trackBKey: $trackBKey, ')
          ..write('trackBBpm: $trackBBpm, ')
          ..write('targetBpm: $targetBpm, ')
          ..write('pitchShiftSemitones: $pitchShiftSemitones, ')
          ..write('pitchShiftCents: $pitchShiftCents, ')
          ..write('notes: $notes, ')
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
  late final $MashupPairsTable mashupPairs = $MashupPairsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    analysisCache,
    mashupPairs,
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
typedef $$MashupPairsTableCreateCompanionBuilder =
    MashupPairsCompanion Function({
      required String id,
      required String trackATitle,
      required String trackAKey,
      required double trackABpm,
      required String trackBTitle,
      required String trackBKey,
      required double trackBBpm,
      Value<double?> targetBpm,
      required double pitchShiftSemitones,
      required double pitchShiftCents,
      Value<String> notes,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MashupPairsTableUpdateCompanionBuilder =
    MashupPairsCompanion Function({
      Value<String> id,
      Value<String> trackATitle,
      Value<String> trackAKey,
      Value<double> trackABpm,
      Value<String> trackBTitle,
      Value<String> trackBKey,
      Value<double> trackBBpm,
      Value<double?> targetBpm,
      Value<double> pitchShiftSemitones,
      Value<double> pitchShiftCents,
      Value<String> notes,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$MashupPairsTableFilterComposer
    extends Composer<_$AppDatabase, $MashupPairsTable> {
  $$MashupPairsTableFilterComposer({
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

  ColumnFilters<String> get trackATitle => $composableBuilder(
    column: $table.trackATitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackAKey => $composableBuilder(
    column: $table.trackAKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trackABpm => $composableBuilder(
    column: $table.trackABpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackBTitle => $composableBuilder(
    column: $table.trackBTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackBKey => $composableBuilder(
    column: $table.trackBKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trackBBpm => $composableBuilder(
    column: $table.trackBBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetBpm => $composableBuilder(
    column: $table.targetBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pitchShiftSemitones => $composableBuilder(
    column: $table.pitchShiftSemitones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pitchShiftCents => $composableBuilder(
    column: $table.pitchShiftCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MashupPairsTableOrderingComposer
    extends Composer<_$AppDatabase, $MashupPairsTable> {
  $$MashupPairsTableOrderingComposer({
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

  ColumnOrderings<String> get trackATitle => $composableBuilder(
    column: $table.trackATitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackAKey => $composableBuilder(
    column: $table.trackAKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trackABpm => $composableBuilder(
    column: $table.trackABpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackBTitle => $composableBuilder(
    column: $table.trackBTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackBKey => $composableBuilder(
    column: $table.trackBKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trackBBpm => $composableBuilder(
    column: $table.trackBBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetBpm => $composableBuilder(
    column: $table.targetBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pitchShiftSemitones => $composableBuilder(
    column: $table.pitchShiftSemitones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pitchShiftCents => $composableBuilder(
    column: $table.pitchShiftCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MashupPairsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MashupPairsTable> {
  $$MashupPairsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackATitle => $composableBuilder(
    column: $table.trackATitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackAKey =>
      $composableBuilder(column: $table.trackAKey, builder: (column) => column);

  GeneratedColumn<double> get trackABpm =>
      $composableBuilder(column: $table.trackABpm, builder: (column) => column);

  GeneratedColumn<String> get trackBTitle => $composableBuilder(
    column: $table.trackBTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackBKey =>
      $composableBuilder(column: $table.trackBKey, builder: (column) => column);

  GeneratedColumn<double> get trackBBpm =>
      $composableBuilder(column: $table.trackBBpm, builder: (column) => column);

  GeneratedColumn<double> get targetBpm =>
      $composableBuilder(column: $table.targetBpm, builder: (column) => column);

  GeneratedColumn<double> get pitchShiftSemitones => $composableBuilder(
    column: $table.pitchShiftSemitones,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pitchShiftCents => $composableBuilder(
    column: $table.pitchShiftCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MashupPairsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MashupPairsTable,
          MashupPair,
          $$MashupPairsTableFilterComposer,
          $$MashupPairsTableOrderingComposer,
          $$MashupPairsTableAnnotationComposer,
          $$MashupPairsTableCreateCompanionBuilder,
          $$MashupPairsTableUpdateCompanionBuilder,
          (
            MashupPair,
            BaseReferences<_$AppDatabase, $MashupPairsTable, MashupPair>,
          ),
          MashupPair,
          PrefetchHooks Function()
        > {
  $$MashupPairsTableTableManager(_$AppDatabase db, $MashupPairsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MashupPairsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MashupPairsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MashupPairsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trackATitle = const Value.absent(),
                Value<String> trackAKey = const Value.absent(),
                Value<double> trackABpm = const Value.absent(),
                Value<String> trackBTitle = const Value.absent(),
                Value<String> trackBKey = const Value.absent(),
                Value<double> trackBBpm = const Value.absent(),
                Value<double?> targetBpm = const Value.absent(),
                Value<double> pitchShiftSemitones = const Value.absent(),
                Value<double> pitchShiftCents = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MashupPairsCompanion(
                id: id,
                trackATitle: trackATitle,
                trackAKey: trackAKey,
                trackABpm: trackABpm,
                trackBTitle: trackBTitle,
                trackBKey: trackBKey,
                trackBBpm: trackBBpm,
                targetBpm: targetBpm,
                pitchShiftSemitones: pitchShiftSemitones,
                pitchShiftCents: pitchShiftCents,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trackATitle,
                required String trackAKey,
                required double trackABpm,
                required String trackBTitle,
                required String trackBKey,
                required double trackBBpm,
                Value<double?> targetBpm = const Value.absent(),
                required double pitchShiftSemitones,
                required double pitchShiftCents,
                Value<String> notes = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MashupPairsCompanion.insert(
                id: id,
                trackATitle: trackATitle,
                trackAKey: trackAKey,
                trackABpm: trackABpm,
                trackBTitle: trackBTitle,
                trackBKey: trackBKey,
                trackBBpm: trackBBpm,
                targetBpm: targetBpm,
                pitchShiftSemitones: pitchShiftSemitones,
                pitchShiftCents: pitchShiftCents,
                notes: notes,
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

typedef $$MashupPairsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MashupPairsTable,
      MashupPair,
      $$MashupPairsTableFilterComposer,
      $$MashupPairsTableOrderingComposer,
      $$MashupPairsTableAnnotationComposer,
      $$MashupPairsTableCreateCompanionBuilder,
      $$MashupPairsTableUpdateCompanionBuilder,
      (
        MashupPair,
        BaseReferences<_$AppDatabase, $MashupPairsTable, MashupPair>,
      ),
      MashupPair,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AnalysisCacheTableTableManager get analysisCache =>
      $$AnalysisCacheTableTableManager(_db, _db.analysisCache);
  $$MashupPairsTableTableManager get mashupPairs =>
      $$MashupPairsTableTableManager(_db, _db.mashupPairs);
}
