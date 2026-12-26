import 'package:djneed/features/harmonic_lab/domain/camelot_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CamelotMath', () {
    test('contains all 24 unique Camelot keys', () {
      expect(CamelotMath.allKeys.length, 24);
      final codes = CamelotMath.allKeys.map((k) => k.camelot).toSet();
      expect(codes.length, 24);
    });

    test('maps Camelot and standard notation accurately', () {
      expect(CamelotMath.fromCamelot('9A')?.standardName, 'Em');
      expect(CamelotMath.fromCamelot('8B')?.standardName, 'C');
      expect(CamelotMath.fromStandard('Em')?.camelot, '9A');
      expect(CamelotMath.fromStandard('G#m')?.camelot, '1A');
      expect(CamelotMath.fromStandard('C#')?.camelot, '3B');
    });

    test('computes harmonic matches with 12 <-> 1 wrap-around', () {
      final key12A = CamelotMath.fromCamelot('12A')!;
      final matches12A = CamelotMath.getHarmonicMatches(key12A)
          .map((m) => m.key.camelot)
          .toSet();
      expect(matches12A, {'12A', '1A', '11A', '12B'});

      final key1A = CamelotMath.fromCamelot('1A')!;
      final matches1A = CamelotMath.getHarmonicMatches(key1A)
          .map((m) => m.key.camelot)
          .toSet();
      expect(matches1A, {'1A', '2A', '12A', '1B'});

      final key9A = CamelotMath.fromCamelot('9A')!;
      final rel9A = CamelotMath.getHarmonicMatches(key9A)
          .firstWhere((m) => m.relation == HarmonicRelation.relative);
      expect(rel9A.key.camelot, '9B');
    });

    test('computes shortest pitch shift in semitones and cents', () {
      final c = CamelotMath.fromStandard('C')!;
      final b = CamelotMath.fromStandard('B')!;
      final cToB = CamelotMath.calculateShortestPitchShift(c, b);
      expect(cToB.semitones, -1);
      expect(cToB.cents, -100);

      final d = CamelotMath.fromStandard('D')!;
      final cToD = CamelotMath.calculateShortestPitchShift(c, d);
      expect(cToD.semitones, 2);
      expect(cToD.cents, 200);

      final em = CamelotMath.fromCamelot('9A')!;
      final bm = CamelotMath.fromCamelot('10A')!;
      final emToBm = CamelotMath.calculateShortestPitchShift(em, bm);
      expect(emToBm.isHarmonicMatch, isTrue);
      expect(emToBm.semitones, -5);
      expect(emToBm.cents, -500);
    });

    test('calculates delay times accurately at 120 BPM', () {
      final entries = CamelotMath.calculateDelayTimes(120);
      final byDiv = {for (final e in entries) e.division: e.milliseconds};

      expect(byDiv['1/4'], closeTo(500.0, 0.01));
      expect(byDiv['1/8'], closeTo(250.0, 0.01));
      expect(byDiv['1/8D'], closeTo(375.0, 0.01));
      expect(byDiv['1/16'], closeTo(125.0, 0.01));
      expect(byDiv['1/4T'], closeTo(333.33, 0.01));
    });

    test('maps Traktor Open Key notation accurately', () {
      expect(CamelotMath.fromCamelot('8A')?.openKey, '1m');
      expect(CamelotMath.fromCamelot('8B')?.openKey, '1d');
      expect(CamelotMath.fromCamelot('9A')?.openKey, '2m');
      expect(CamelotMath.fromCamelot('1A')?.openKey, '6m');
    });

    test('returns 7 accurate diatonic scale notes', () {
      final em = CamelotMath.fromCamelot('9A')!;
      expect(
        CamelotMath.getScaleNotes(em),
        ['E', 'F#', 'G', 'A', 'B', 'C', 'D'],
      );

      final fMaj = CamelotMath.fromCamelot('7B')!;
      expect(
        CamelotMath.getScaleNotes(fMaj),
        ['F', 'G', 'A', 'Bb', 'C', 'D', 'E'],
      );
    });

    test('computes pro/creative harmonic moves accurately', () {
      final em = CamelotMath.fromCamelot('9A')!; // E minor
      final moves = CamelotMath.getCreativeMatches(em);
      expect(moves.length, 4);

      final byRel = {for (final m in moves) m.relation: m.key};
      expect(byRel[CreativeRelation.energyBoost2]?.camelot, '11A');
      expect(byRel[CreativeRelation.semitoneLift]?.camelot, '4A'); // Fm (+1 semitone)
      expect(byRel[CreativeRelation.parallelMode]?.pitchClass, em.pitchClass);
      expect(byRel[CreativeRelation.parallelMode]?.camelot, '12B'); // E major
      expect(byRel[CreativeRelation.diagonalMood]?.camelot, '8B'); // C major
    });
  });
}
