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
  static const int currentSchemaVersion = 2;
  static const String appIdentifier = 'DJNeed';

  /// Serializes all [TrackIdea] rows into a pretty-printed JSON backup string.
  static String exportToJsonString(
    List<TrackIdea> ideas, {
    DateTime? exportedAt,
  }) {
    final timestamp = (exportedAt ?? DateTime.now().toUtc()).toIso8601String();
    final payload = {
      'app': appIdentifier,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': timestamp,
      'ideas': ideas.map(_ideaToJson).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses and validates a JSON backup string into [TrackIdea] instances.
  static List<TrackIdea> importFromJsonString(String jsonStr) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonStr);
    } on FormatException catch (e) {
      throw VaultBackupException('Invalid JSON format: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const VaultBackupException('Backup root must be a JSON object.');
    }

    final rawIdeas = decoded['ideas'];
    if (rawIdeas is! List) {
      throw const VaultBackupException('Missing or invalid "ideas" list in backup.');
    }

    final results = <TrackIdea>[];
    for (var i = 0; i < rawIdeas.length; i++) {
      final item = rawIdeas[i];
      if (item is! Map<String, dynamic>) {
        throw VaultBackupException('Invalid idea entry at index $i.');
      }
      results.add(_ideaFromJson(item, i));
    }
    return results;
  }

  /// Writes backup JSON to a temporary file and opens the OS share sheet.
  static Future<File> exportAndShare(List<TrackIdea> ideas) async {
    final jsonContent = exportToJsonString(ideas);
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
  static Future<List<TrackIdea>?> pickAndImport() async {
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

  static Map<String, dynamic> _ideaToJson(TrackIdea idea) {
    return {
      'id': idea.id,
      'title': idea.title,
      'artist': idea.artist,
      'tag': idea.tag,
      'bpm': idea.bpm,
      'camelotKey': idea.camelotKey,
      'notes': idea.notes,
      'isDone': idea.isDone,
      'createdAt': idea.createdAt,
    };
  }

  static TrackIdea _ideaFromJson(Map<String, dynamic> map, int index) {
    String requireString(String key) {
      final value = map[key];
      if (value is! String || value.isEmpty) {
        throw VaultBackupException('Idea[$index] missing valid "$key".');
      }
      return value;
    }

    final rawBpm = map['bpm'];
    final double? bpm;
    if (rawBpm == null) {
      bpm = null;
    } else if (rawBpm is num && rawBpm.isFinite) {
      bpm = rawBpm.toDouble();
    } else {
      throw VaultBackupException('Idea[$index] has invalid "bpm".');
    }

    final rawKey = map['camelotKey'];
    final String? camelotKey;
    if (rawKey == null) {
      camelotKey = null;
    } else if (rawKey is String) {
      camelotKey = rawKey.isEmpty ? null : rawKey;
    } else {
      throw VaultBackupException('Idea[$index] has invalid "camelotKey".');
    }

    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is! int) {
      throw VaultBackupException('Idea[$index] missing valid integer "createdAt".');
    }

    final rawArtist = map['artist'];
    final rawTag = map['tag'];
    final rawNotes = map['notes'];
    final rawIsDone = map['isDone'];

    return TrackIdea(
      id: requireString('id'),
      title: requireString('title'),
      artist: rawArtist is String ? rawArtist : '',
      tag: (rawTag is String && rawTag.isNotEmpty) ? rawTag : 'Idea',
      bpm: bpm,
      camelotKey: camelotKey,
      notes: rawNotes is String ? rawNotes : '',
      isDone: rawIsDone is bool ? rawIsDone : false,
      createdAt: rawCreatedAt,
    );
  }
}
