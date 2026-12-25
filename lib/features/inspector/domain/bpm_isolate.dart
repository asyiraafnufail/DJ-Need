import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

enum BpmRange {
  range68To135('68–135', 68.0, 135.0),
  range88To175('88–175', 88.0, 175.0),
  range100To200('100–200', 100.0, 200.0),
  auto('Auto', 60.0, 200.0);

  const BpmRange(this.label, this.minBpm, this.maxBpm);

  final String label;
  final double minBpm;
  final double maxBpm;

  static BpmRange fromLabel(String value) {
    return BpmRange.values.firstWhere(
      (r) => r.label == value || r.name == value,
      orElse: () => BpmRange.auto,
    );
  }
}

@immutable
class BpmAnalysisResult {
  const BpmAnalysisResult({
    required this.detectedBpm,
    required this.confidence,
    required this.hasTempoDrift,
    required this.energyBars,
    required this.bpmRange,
  });

  final double detectedBpm;

  /// Normalized confidence score in `0.0..1.0`.
  final double confidence;

  /// True if the first and second halves of the track diverge significantly.
  final bool hasTempoDrift;

  /// Normalized bar heights (`0.0..1.0`) for the mini energy chart.
  final List<double> energyBars;

  final BpmRange bpmRange;
}

/// Runs full-track autocorrelation BPM estimation inside a background [Isolate].
Future<BpmAnalysisResult> analyzeBpmInIsolate({
  required Float32List onsetEnvelope,
  required double envelopeRateHz,
  required BpmRange bpmRange,
}) {
  return Isolate.run(
    () => analyzeOnsetEnvelope(
      onsetEnvelope: onsetEnvelope,
      envelopeRateHz: envelopeRateHz,
      bpmRange: bpmRange,
    ),
  );
}

/// Pure Dart autocorrelation BPM engine operating on a compact onset envelope.
BpmAnalysisResult analyzeOnsetEnvelope({
  required Float32List onsetEnvelope,
  required double envelopeRateHz,
  required BpmRange bpmRange,
  int barCount = 48,
}) {
  if (onsetEnvelope.isEmpty || envelopeRateHz <= 0) {
    return BpmAnalysisResult(
      detectedBpm: 0,
      confidence: 0,
      hasTempoDrift: false,
      energyBars: List.filled(barCount, 0),
      bpmRange: bpmRange,
    );
  }

  final energyBars = _buildEnergyBars(onsetEnvelope, barCount);

  final fullEstimate = _estimateSegmentBpm(
    onsetEnvelope,
    0,
    onsetEnvelope.length,
    envelopeRateHz,
    bpmRange,
  );

  // Split-half tempo drift detection for tracks >= 20 seconds.
  var hasDrift = false;
  final durationSec = onsetEnvelope.length / envelopeRateHz;
  if (durationSec >= 20.0) {
    final mid = onsetEnvelope.length ~/ 2;
    final firstHalf = _estimateSegmentBpm(
      onsetEnvelope,
      0,
      mid,
      envelopeRateHz,
      bpmRange,
    );
    final secondHalf = _estimateSegmentBpm(
      onsetEnvelope,
      mid,
      onsetEnvelope.length,
      envelopeRateHz,
      bpmRange,
    );

    if (firstHalf.confidence >= 0.25 && secondHalf.confidence >= 0.25) {
      if ((firstHalf.bpm - secondHalf.bpm).abs() > 2.5) {
        hasDrift = true;
      }
    }
  }

  return BpmAnalysisResult(
    detectedBpm: fullEstimate.bpm,
    confidence: fullEstimate.confidence,
    hasTempoDrift: hasDrift,
    energyBars: energyBars,
    bpmRange: bpmRange,
  );
}

class _SegmentEstimate {
  const _SegmentEstimate(this.bpm, this.confidence);
  final double bpm;
  final double confidence;
}

_SegmentEstimate _estimateSegmentBpm(
  Float32List env,
  int start,
  int end,
  double rateHz,
  BpmRange range,
) {
  final n = end - start;
  if (n < (rateHz * 4).round()) {
    return const _SegmentEstimate(0, 0);
  }

  // Zero-mean normalize the segment so silent DC bias doesn't distort peaks.
  var sum = 0.0;
  for (var i = start; i < end; i++) {
    sum += env[i];
  }
  final mean = sum / n;

  final centered = Float64List(n);
  var energy = 0.0;
  for (var i = 0; i < n; i++) {
    final v = env[start + i] - mean;
    centered[i] = v;
    energy += v * v;
  }

  if (energy <= 1e-12) {
    return const _SegmentEstimate(0, 0);
  }

  final minLag = math.max(1, (60.0 * rateHz / range.maxBpm).floor());
  final maxLag = math.min(n - 2, (60.0 * rateHz / range.minBpm).ceil());
  if (maxLag <= minLag + 2) {
    return const _SegmentEstimate(0, 0);
  }

  final rawScores = Float64List(maxLag - minLag + 1);
  final weightedScores = Float64List(maxLag - minLag + 1);

  var meanRaw = 0.0;
  var bestIdx = 0;
  var bestWeighted = double.negativeInfinity;

  for (var lag = minLag; lag <= maxLag; lag++) {
    var corr = 0.0;
    final limit = n - lag;
    for (var i = 0; i < limit; i++) {
      corr += centered[i] * centered[i + lag];
    }
    // Normalize by overlap length for unbiased comparison across lags.
    final normalized = corr / limit;
    final idx = lag - minLag;
    rawScores[idx] = normalized;
    meanRaw += normalized;

    var weight = 1.0;
    if (range == BpmRange.auto) {
      // Gentle perceptual prior centered near 120 BPM (log-normal)
      final bpm = (60.0 * rateHz) / lag;
      final octaveDist = math.log(bpm / 120.0) / math.ln2;
      weight = math.exp(-0.5 * octaveDist * octaveDist / (0.85 * 0.85));
    }

    final weighted = normalized * weight;
    weightedScores[idx] = weighted;
    if (weighted > bestWeighted) {
      bestWeighted = weighted;
      bestIdx = idx;
    }
  }

  meanRaw /= rawScores.length;
  final bestRaw = rawScores[bestIdx];

  // Parabolic interpolation on the raw autocorrelation around the peak lag.
  var refinedLag = (minLag + bestIdx).toDouble();
  if (bestIdx > 0 && bestIdx < rawScores.length - 1) {
    final alpha = rawScores[bestIdx - 1];
    final beta = rawScores[bestIdx];
    final gamma = rawScores[bestIdx + 1];
    final denom = alpha - 2 * beta + gamma;
    if (denom.abs() > 1e-12) {
      final delta = (0.5 * (alpha - gamma) / denom).clamp(-0.5, 0.5);
      refinedLag += delta;
    }
  }

  final bpm = ((60.0 * rateHz) / refinedLag).clamp(range.minBpm, range.maxBpm);

  // Confidence from peak-to-variance ratio bounded into [0, 1].
  var variance = 0.0;
  for (var i = 0; i < rawScores.length; i++) {
    final d = rawScores[i] - meanRaw;
    variance += d * d;
  }
  final stdDev = math.sqrt(variance / rawScores.length);
  final zScore = stdDev > 1e-12 ? (bestRaw - meanRaw) / stdDev : 0.0;
  final confidence = (zScore / 6.0).clamp(0.0, 1.0);

  return _SegmentEstimate(bpm, confidence);
}

List<double> _buildEnergyBars(Float32List env, int barCount) {
  if (barCount <= 0) return const [];
  final bars = List<double>.filled(barCount, 0);
  final chunkSize = env.length / barCount;
  var maxVal = 0.0;

  for (var b = 0; b < barCount; b++) {
    final start = (b * chunkSize).floor();
    final end = math.min(env.length, ((b + 1) * chunkSize).ceil());
    if (end <= start) continue;

    var sum = 0.0;
    for (var i = start; i < end; i++) {
      sum += env[i];
    }
    final avg = sum / (end - start);
    bars[b] = avg;
    if (avg > maxVal) maxVal = avg;
  }

  if (maxVal > 1e-9) {
    for (var b = 0; b < barCount; b++) {
      bars[b] = (bars[b] / maxVal).clamp(0.05, 1.0);
    }
  }
  return bars;
}
