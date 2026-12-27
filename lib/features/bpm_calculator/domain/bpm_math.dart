/// A harmonic/rhythmic tempo bridge derived from the active BPM.
class BpmBridge {
  const BpmBridge({
    required this.ratioLabel,
    required this.title,
    required this.bpm,
    required this.tip,
  });

  final String ratioLabel;
  final String title;
  final double bpm;
  final String tip;
}

/// Pitch fader percentage calculation between two track tempos.
class PitchFaderResult {
  const PitchFaderResult({
    required this.fromBpm,
    required this.toBpm,
    required this.percent,
    required this.deltaBpm,
    required this.rangeLabel,
    required this.isSafeRange,
  });

  final double fromBpm;
  final double toBpm;
  final double percent;
  final double deltaBpm;
  final String rangeLabel;
  final bool isSafeRange;

  String get formattedPercent {
    final sign = percent > 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(2)}%';
  }

  String get formattedDelta {
    final sign = deltaBpm > 0 ? '+' : '';
    return '$sign${deltaBpm.toStringAsFixed(1)} BPM';
  }
}

/// Pure offline BPM math for tempo bridges and DJ pitch fader percentage.
abstract final class BpmMath {
  static const double minBpm = 30.0;
  static const double maxBpm = 300.0;

  static double clampBpm(double bpm) => bpm.clamp(minBpm, maxBpm).toDouble();

  /// Returns Half-Time (`÷2`), Double-Time (`×2`), `3/4`, and `4/3` bridges.
  static List<BpmBridge> calculateBridges(double bpm) {
    if (!bpm.isFinite || bpm <= 0) return const [];
    return [
      BpmBridge(
        ratioLabel: '÷2',
        title: 'Half-Time',
        bpm: bpm / 2.0,
        tip: 'Hip-hop / Trap drop',
      ),
      BpmBridge(
        ratioLabel: '×2',
        title: 'Double-Time',
        bpm: bpm * 2.0,
        tip: 'DnB / Hard lift',
      ),
      BpmBridge(
        ratioLabel: '3/4',
        title: '3/4 Bridge',
        bpm: bpm * 0.75,
        tip: 'House → Hip-hop',
      ),
      BpmBridge(
        ratioLabel: '4/3',
        title: '4/3 Bridge',
        bpm: bpm * (4.0 / 3.0),
        tip: 'Hip-hop → House',
      ),
    ];
  }

  /// Calculates the required pitch fader `%` to match [fromBpm] to [toBpm].
  static PitchFaderResult calculatePitchFader(double fromBpm, double toBpm) {
    if (!fromBpm.isFinite || !toBpm.isFinite || fromBpm <= 0 || toBpm <= 0) {
      return const PitchFaderResult(
        fromBpm: 0,
        toBpm: 0,
        percent: 0,
        deltaBpm: 0,
        rangeLabel: '—',
        isSafeRange: false,
      );
    }

    final delta = toBpm - fromBpm;
    final pct = (delta / fromBpm) * 100.0;
    final absPct = pct.abs();

    final String rangeLabel;
    if (absPct <= 6.0) {
      rangeLabel = '±6%';
    } else if (absPct <= 8.0) {
      rangeLabel = '±8%';
    } else if (absPct <= 10.0) {
      rangeLabel = '±10%';
    } else {
      rangeLabel = 'Wide';
    }

    return PitchFaderResult(
      fromBpm: fromBpm,
      toBpm: toBpm,
      percent: pct,
      deltaBpm: delta,
      rangeLabel: rangeLabel,
      isSafeRange: absPct <= 8.0,
    );
  }

  /// Calculates average BPM from a rolling list of tap timestamps (epoch ms).
  static double? bpmFromTapTimestamps(List<int> timestampsMs) {
    if (timestampsMs.length < 2) return null;
    double totalDiff = 0;
    int validIntervals = 0;
    for (var i = 1; i < timestampsMs.length; i++) {
      final diff = timestampsMs[i] - timestampsMs[i - 1];
      if (diff > 150 && diff < 2500) {
        totalDiff += diff;
        validIntervals++;
      }
    }
    if (validIntervals == 0) return null;
    final avgMs = totalDiff / validIntervals;
    return clampBpm(60000.0 / avgMs);
  }
}
