import 'package:djneed/core/database/app_database.dart';
import 'package:djneed/features/vault/domain/json_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonBackupService', () {
    test('round-trips MashupPair list with 100% field integrity', () {
      final original = [
        const MashupPair(
          id: 'pair-001',
          trackATitle: 'Midnight Echo',
          trackAKey: '9A',
          trackABpm: 124.0,
          trackBTitle: 'Neon Horizon',
          trackBKey: '10A',
          trackBBpm: 126.5,
          targetBpm: 125.0,
          pitchShiftSemitones: -5.0,
          pitchShiftCents: -500.0,
          notes: 'Drop swap at 01:45',
          createdAt: 1700000000000,
        ),
        const MashupPair(
          id: 'pair-002',
          trackATitle: 'Sub Bassline',
          trackAKey: '4A',
          trackABpm: 128.0,
          trackBTitle: 'Warehouse Vocal',
          trackBKey: '4B',
          trackBBpm: 128.0,
          targetBpm: null,
          pitchShiftSemitones: 0.0,
          pitchShiftCents: 0.0,
          notes: '',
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
        expect(restored[i].trackATitle, original[i].trackATitle);
        expect(restored[i].trackAKey, original[i].trackAKey);
        expect(restored[i].trackABpm, original[i].trackABpm);
        expect(restored[i].trackBTitle, original[i].trackBTitle);
        expect(restored[i].trackBKey, original[i].trackBKey);
        expect(restored[i].trackBBpm, original[i].trackBBpm);
        expect(restored[i].targetBpm, original[i].targetBpm);
        expect(restored[i].pitchShiftSemitones, original[i].pitchShiftSemitones);
        expect(restored[i].pitchShiftCents, original[i].pitchShiftCents);
        expect(restored[i].notes, original[i].notes);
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
        () => JsonBackupService.importFromJsonString('{"pairs":[{"id":"only-id"}]}'),
        throwsA(isA<VaultBackupException>()),
      );
    });
  });
}
