import 'package:djneed/features/bpm_calculator/domain/bpm_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BpmMath.calculateBridges', () {
    test('calculates Half, Double, 3/4, and 4/3 accurately at 128 BPM', () {
      final bridges = BpmMath.calculateBridges(128.0);
      expect(bridges.length, 4);

      expect(bridges[0].ratioLabel, '÷2');
      expect(bridges[0].bpm, closeTo(64.0, 0.01));

      expect(bridges[1].ratioLabel, '×2');
      expect(bridges[1].bpm, closeTo(256.0, 0.01));

      expect(bridges[2].ratioLabel, '3/4');
      expect(bridges[2].bpm, closeTo(96.0, 0.01));

      expect(bridges[3].ratioLabel, '4/3');
      expect(bridges[3].bpm, closeTo(170.67, 0.01));
    });

    test('returns empty list for zero or invalid BPM', () {
      expect(BpmMath.calculateBridges(0), isEmpty);
      expect(BpmMath.calculateBridges(-120), isEmpty);
      expect(BpmMath.calculateBridges(double.nan), isEmpty);
    });
  });

  group('BpmMath.calculatePitchFader', () {
    test('124 -> 128 is +3.23% within ±6%', () {
      final result = BpmMath.calculatePitchFader(124.0, 128.0);
      expect(result.percent, closeTo(3.23, 0.01));
      expect(result.deltaBpm, closeTo(4.0, 0.01));
      expect(result.rangeLabel, '±6%');
      expect(result.isSafeRange, isTrue);
      expect(result.formattedPercent, '+3.23%');
      expect(result.formattedDelta, '+4.0 BPM');
    });

    test('128 -> 120 is -6.25% within ±8%', () {
      final result = BpmMath.calculatePitchFader(128.0, 120.0);
      expect(result.percent, closeTo(-6.25, 0.01));
      expect(result.deltaBpm, closeTo(-8.0, 0.01));
      expect(result.rangeLabel, '±8%');
      expect(result.isSafeRange, isTrue);
      expect(result.formattedPercent, '-6.25%');
      expect(result.formattedDelta, '-8.0 BPM');
    });

    test('100 -> 120 is +20.00% Wide', () {
      final result = BpmMath.calculatePitchFader(100.0, 120.0);
      expect(result.percent, closeTo(20.0, 0.01));
      expect(result.rangeLabel, 'Wide');
      expect(result.isSafeRange, isFalse);
      expect(result.formattedPercent, '+20.00%');
    });

    test('handles zero or negative BPM safely', () {
      final result = BpmMath.calculatePitchFader(0, 128.0);
      expect(result.percent, 0);
      expect(result.rangeLabel, '—');
      expect(result.isSafeRange, isFalse);
    });
  });
}
