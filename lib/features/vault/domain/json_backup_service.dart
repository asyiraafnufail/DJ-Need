import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';

class VaultBackupException implements Exception {
  const VaultBackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

class JsonBackupService {
  static const int currentSchemaVersion = 1;
  static const String appIdentifier = 'DJNeed';

  /// Serializes all [MashupPair] rows into a pretty-printed JSON backup string.
  static String exportToJsonString(
    List<MashupPair> pairs, {
    DateTime? exportedAt,
  }) {
    final timestamp = (exportedAt ?? DateTime.now().toUtc()).toIso8601String();
    final payload = {
      'app': appIdentifier,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': timestamp,
      'pairs': pairs.map(_pairToJson).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses and validates a JSON backup string into [MashupPair] instances.
  static List<MashupPair> importFromJsonString(String jsonStr) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonStr);
    } on FormatException catch (e) {
      throw VaultBackupException('Invalid JSON format: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const VaultBackupException('Backup root must be a JSON object.');
    }

    final rawPairs = decoded['pairs'];
    if (rawPairs is! List) {
      throw const VaultBackupException('Missing or invalid "pairs" list in backup.');
    }

    final results = <MashupPair>[];
    for (var i = 0; i < rawPairs.length; i++) {
      final item = rawPairs[i];
      if (item is! Map<String, dynamic>) {
        throw VaultBackupException('Invalid pair entry at index $i.');
      }
      results.add(_pairFromJson(item, i));
    }
    return results;
  }

  /// Writes backup JSON to a temporary file and opens the OS share sheet.
  static Future<File> exportAndShare(List<MashupPair> pairs) async {
    final jsonContent = exportToJsonString(pairs);
    final tempDir = await getTemporaryDirectory();
    final dateTag = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final file = File(p.join(tempDir.path, 'djneed_vault_$dateTag.json'));
    await file.writeAsString(jsonContent, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'DJNeed Vault Backup',
    );
    return file;
  }

  /// Lets the user pick a local `.json` backup file and parses it.
  static Future<List<MashupPair>?> pickAndImport() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (result == null || result.files.isEmpty) return null;

    final filePath = result.files.single.path;
    if (filePath == null) {
      throw const VaultBackupException('Unable to read selected backup file path.');
    }
    final raw = await File(filePath).readAsString();
    return importFromJsonString(raw);
  }

  static Map<String, dynamic> _pairToJson(MashupPair pair) {
    return {
      'id': pair.id,
      'trackATitle': pair.trackATitle,
      'trackAKey': pair.trackAKey,
      'trackABpm': pair.trackABpm,
      'trackBTitle': pair.trackBTitle,
      'trackBKey': pair.trackBKey,
      'trackBBpm': pair.trackBBpm,
      'targetBpm': pair.targetBpm,
      'pitchShiftSemitones': pair.pitchShiftSemitones,
      'pitchShiftCents': pair.pitchShiftCents,
      'notes': pair.notes,
      'createdAt': pair.createdAt,
    };
  }

  static MashupPair _pairFromJson(Map<String, dynamic> map, int index) {
    String requireString(String key) {
      final value = map[key];
      if (value is! String || value.isEmpty) {
        throw VaultBackupException('Pair[$index] missing valid "$key".');
      }
      return value;
    }

    double requireDouble(String key) {
      final value = map[key];
      if (value is num && value.isFinite) return value.toDouble();
      throw VaultBackupException('Pair[$index] missing valid numeric "$key".');
    }

    final rawTargetBpm = map['targetBpm'];
    final double? targetBpm;
    if (rawTargetBpm == null) {
      targetBpm = null;
    } else if (rawTargetBpm is num && rawTargetBpm.isFinite) {
      targetBpm = rawTargetBpm.toDouble();
    } else {
      throw VaultBackupException('Pair[$index] has invalid "targetBpm".');
    }

    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is! int) {
      throw VaultBackupException('Pair[$index] missing valid integer "createdAt".');
    }

    final rawNotes = map['notes'];
    final notes = rawNotes is String ? rawNotes : '';

    return MashupPair(
      id: requireString('id'),
      trackATitle: requireString('trackATitle'),
      trackAKey: requireString('trackAKey'),
      trackABpm: requireDouble('trackABpm'),
      trackBTitle: requireString('trackBTitle'),
      trackBKey: requireString('trackBKey'),
      trackBBpm: requireDouble('trackBBpm'),
      targetBpm: targetBpm,
      pitchShiftSemitones: requireDouble('pitchShiftSemitones'),
      pitchShiftCents: requireDouble('pitchShiftCents'),
      notes: notes,
      createdAt: rawCreatedAt,
    );
  }
}
