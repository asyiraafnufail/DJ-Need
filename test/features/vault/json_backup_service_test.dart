import 'package:djneed/core/database/app_database.dart';
import 'package:djneed/features/vault/domain/json_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonBackupService', () {
    test('round-trips TrackIdea list with 100% field integrity', () {
      final original = [
        const TrackIdea(
          id: 'idea-001',
          title: 'Delilah (pull me out of this)',
          artist: 'Fred again..',
          tag: 'Opener',
          bpm: 134.0,
          camelotKey: '9A',
          notes: 'Great vocal intro',
          isDone: false,
          createdAt: 1700000000000,
        ),
        const TrackIdea(
          id: 'idea-002',
          title: 'Quick vocal chop idea',
          artist: '',
          tag: 'Idea',
          bpm: null,
          camelotKey: null,
          notes: '',
          isDone: true,
          createdAt: 1700000050000,
        ),
      ];

      final jsonStr = JsonBackupService.exportToJsonString(
        original,
        exportedAt: DateTime.utc(2026, 12, 26),
      );
      final restored = JsonBackupService.importFromJsonString(jsonStr);

      expect(restored.length, original.length);
      for (var i = 0; i < original.length; i++) {
        expect(restored[i].id, original[i].id);
        expect(restored[i].title, original[i].title);
        expect(restored[i].artist, original[i].artist);
        expect(restored[i].tag, original[i].tag);
        expect(restored[i].bpm, original[i].bpm);
        expect(restored[i].camelotKey, original[i].camelotKey);
        expect(restored[i].notes, original[i].notes);
        expect(restored[i].isDone, original[i].isDone);
        expect(restored[i].createdAt, original[i].createdAt);
      }
    });

    test('throws VaultBackupException on malformed or incomplete JSON', () {
      expect(
        () => JsonBackupService.importFromJsonString('{not valid json'),
        throwsA(isA<VaultBackupException>()),
      );
      expect(
        () => JsonBackupService.importFromJsonString('{"app":"DJNeed"}'),
        throwsA(isA<VaultBackupException>()),
      );
      expect(
        () => JsonBackupService.importFromJsonString('{"ideas":[{"id":"only-id"}]}'),
        throwsA(isA<VaultBackupException>()),
      );
    });
  });
}
