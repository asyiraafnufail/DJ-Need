import 'dart:math' as math;
import 'dart:typed_data';

import 'package:djneed/features/inspector/domain/bpm_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

Float32List _generatePulseEnvelope({
  required double bpm,
  required double durationSec,
  double rateHz = 100.0,
}) {
  final totalSamples = (durationSec * rateHz).round();
  final env = Float32List(totalSamples);
  final beatPeriod = (60.0 / bpm) * rateHz;

  for (var beat = 0; ; beat++) {
    final pos = (beat * beatPeriod).round();
    if (pos >= totalSamples) break;
    env[pos] = 1.0;
    if (pos + 1 < totalSamples) env[pos + 1] = 0.6;
    if (pos + 2 < totalSamples) env[pos + 2] = 0.25;
  }
  return env;
}

Float32List _generateDriftingEnvelope({
  required double firstBpm,
  required double secondBpm,
  double halfDurationSec = 15.0,
  double rateHz = 100.0,
}) {
  final first = _generatePulseEnvelope(
    bpm: firstBpm,
    durationSec: halfDurationSec,
    rateHz: rateHz,
  );
  final second = _generatePulseEnvelope(
    bpm: secondBpm,
    durationSec: halfDurationSec,
    rateHz: rateHz,
  );
  final combined = Float32List(first.length + second.length);
  combined.setRange(0, first.length, first);
  combined.setRange(first.length, combined.length, second);
  return combined;
}

void main() {
  group('analyzeOnsetEnvelope', () {
    test('detects steady 120 BPM accurately with high confidence', () {
      final env = _generatePulseEnvelope(bpm: 120.0, durationSec: 30.0);
      final result = analyzeOnsetEnvelope(
        onsetEnvelope: env,
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.range88To175,
      );

      expect(result.detectedBpm, closeTo(120.0, 0.5));
      expect(result.confidence, greaterThan(0.55));
      expect(result.hasTempoDrift, isFalse);
      expect(result.energyBars.length, 48);
    });

    test('detects steady 128 BPM accurately in Auto and 100-200 range', () {
      final env = _generatePulseEnvelope(bpm: 128.0, durationSec: 30.0);
      final autoResult = analyzeOnsetEnvelope(
        onsetEnvelope: env,
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.auto,
      );
      final rangeResult = analyzeOnsetEnvelope(
        onsetEnvelope: env,
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.range100To200,
      );

      expect(autoResult.detectedBpm, closeTo(128.0, 0.6));
      expect(rangeResult.detectedBpm, closeTo(128.0, 0.6));
      expect(autoResult.hasTempoDrift, isFalse);
    });

    test('flags tempo drift when halves diverge from 120 to 128 BPM', () {
      final env = _generateDriftingEnvelope(
        firstBpm: 120.0,
        secondBpm: 128.0,
        halfDurationSec: 15.0,
      );
      final result = analyzeOnsetEnvelope(
        onsetEnvelope: env,
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.range88To175,
      );

      expect(result.hasTempoDrift, isTrue);
    });

    test('handles empty or silent envelope safely', () {
      final emptyResult = analyzeOnsetEnvelope(
        onsetEnvelope: Float32List(0),
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.auto,
      );
      expect(emptyResult.detectedBpm, 0);
      expect(emptyResult.confidence, 0);

      final silent = Float32List(math.max(100, 1000));
      final silentResult = analyzeOnsetEnvelope(
        onsetEnvelope: silent,
        envelopeRateHz: 100.0,
        bpmRange: BpmRange.auto,
      );
      expect(silentResult.detectedBpm, 0);
      expect(silentResult.confidence, 0);
    });
  });
}
