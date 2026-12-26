import 'package:flutter/foundation.dart';

/// Represents one of the 24 musical keys mapped to the Camelot Wheel.
@immutable
class MusicalKey {
  const MusicalKey({
    required this.camelotNumber,
    required this.camelotLetter,
    required this.standardName,
    required this.pitchClass,
    required this.isMinor,
  });

  /// 1..12 on the Camelot Wheel.
  final int camelotNumber;

  /// `'A'` (minor) or `'B'` (major).
  final String camelotLetter;

  /// Standard notation, e.g. `Em`, `C`, `Abm`, `F#`.
  final String standardName;

  /// Chromatic pitch class (C=0, C#/Db=1, ..., B=11).
  final int pitchClass;

  final bool isMinor;

  String get camelot => '$camelotNumber$camelotLetter';

  /// Traktor Open Key notation (e.g. `8A -> 1m`, `8B -> 1d`, `9A -> 2m`).
  String get openKey {
    final openNum = ((camelotNumber - 8) % 12 + 12) % 12 + 1;
    final suffix = isMinor ? 'm' : 'd';
    return '$openNum$suffix';
  }

  String get displayLabel => '$camelot · $standardName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MusicalKey &&
          other.camelotNumber == camelotNumber &&
          other.camelotLetter == camelotLetter;

  @override
  int get hashCode => Object.hash(camelotNumber, camelotLetter);

  @override
  String toString() => '$camelot ($standardName)';
}

enum HarmonicRelation { sameKey, energyUp, energyDown, relative }

@immutable
class HarmonicMatch {
  const HarmonicMatch({required this.key, required this.relation});

  final MusicalKey key;
  final HarmonicRelation relation;

  String get label {
    switch (relation) {
      case HarmonicRelation.sameKey:
        return 'Same Key';
      case HarmonicRelation.energyUp:
        return '+1 Energy';
      case HarmonicRelation.energyDown:
        return '-1 Energy';
      case HarmonicRelation.relative:
        return key.isMinor ? 'Relative Minor' : 'Relative Major';
    }
  }
}

enum CreativeRelation { energyBoost2, semitoneLift, parallelMode, diagonalMood }

@immutable
class CreativeMatch {
  const CreativeMatch({
    required this.key,
    required this.relation,
    required this.title,
    required this.tip,
  });

  final MusicalKey key;
  final CreativeRelation relation;
  final String title;
  final String tip;
}

@immutable
class PitchShiftResult {
  const PitchShiftResult({
    required this.fromKey,
    required this.toKey,
    required this.semitones,
    required this.cents,
    required this.isHarmonicMatch,
  });

  final MusicalKey fromKey;
  final MusicalKey toKey;

  /// Shortest pitch shift in range `[-6, +6]`.
  final int semitones;

  /// `semitones * 100`.
  final int cents;

  final bool isHarmonicMatch;

  String get formattedSemitones {
    if (semitones == 0) return '0 st';
    final sign = semitones > 0 ? '+' : '';
    return '$sign$semitones st';
  }

  String get formattedCents {
    if (cents == 0) return '0 ¢';
    final sign = cents > 0 ? '+' : '';
    return '$sign$cents ¢';
  }
}

@immutable
class DelayTimeEntry {
  const DelayTimeEntry({
    required this.division,
    required this.label,
    required this.milliseconds,
  });

  final String division;
  final String label;
  final double milliseconds;
}

/// Core music theory & tempo calculator utilities for DJNeed Lab.
abstract final class CamelotMath {
  /// All 24 keys ordered by Camelot number 1..12, minor (`A`) then major (`B`).
  static const List<MusicalKey> allKeys = [
    MusicalKey(camelotNumber: 1, camelotLetter: 'A', standardName: 'Abm', pitchClass: 8, isMinor: true),
    MusicalKey(camelotNumber: 1, camelotLetter: 'B', standardName: 'B', pitchClass: 11, isMinor: false),
    MusicalKey(camelotNumber: 2, camelotLetter: 'A', standardName: 'Ebm', pitchClass: 3, isMinor: true),
    MusicalKey(camelotNumber: 2, camelotLetter: 'B', standardName: 'F#', pitchClass: 6, isMinor: false),
    MusicalKey(camelotNumber: 3, camelotLetter: 'A', standardName: 'Bbm', pitchClass: 10, isMinor: true),
    MusicalKey(camelotNumber: 3, camelotLetter: 'B', standardName: 'Db', pitchClass: 1, isMinor: false),
    MusicalKey(camelotNumber: 4, camelotLetter: 'A', standardName: 'Fm', pitchClass: 5, isMinor: true),
    MusicalKey(camelotNumber: 4, camelotLetter: 'B', standardName: 'Ab', pitchClass: 8, isMinor: false),
    MusicalKey(camelotNumber: 5, camelotLetter: 'A', standardName: 'Cm', pitchClass: 0, isMinor: true),
    MusicalKey(camelotNumber: 5, camelotLetter: 'B', standardName: 'Eb', pitchClass: 3, isMinor: false),
    MusicalKey(camelotNumber: 6, camelotLetter: 'A', standardName: 'Gm', pitchClass: 7, isMinor: true),
    MusicalKey(camelotNumber: 6, camelotLetter: 'B', standardName: 'Bb', pitchClass: 10, isMinor: false),
    MusicalKey(camelotNumber: 7, camelotLetter: 'A', standardName: 'Dm', pitchClass: 2, isMinor: true),
    MusicalKey(camelotNumber: 7, camelotLetter: 'B', standardName: 'F', pitchClass: 5, isMinor: false),
    MusicalKey(camelotNumber: 8, camelotLetter: 'A', standardName: 'Am', pitchClass: 9, isMinor: true),
    MusicalKey(camelotNumber: 8, camelotLetter: 'B', standardName: 'C', pitchClass: 0, isMinor: false),
    MusicalKey(camelotNumber: 9, camelotLetter: 'A', standardName: 'Em', pitchClass: 4, isMinor: true),
    MusicalKey(camelotNumber: 9, camelotLetter: 'B', standardName: 'G', pitchClass: 7, isMinor: false),
    MusicalKey(camelotNumber: 10, camelotLetter: 'A', standardName: 'Bm', pitchClass: 11, isMinor: true),
    MusicalKey(camelotNumber: 10, camelotLetter: 'B', standardName: 'D', pitchClass: 2, isMinor: false),
    MusicalKey(camelotNumber: 11, camelotLetter: 'A', standardName: 'F#m', pitchClass: 6, isMinor: true),
    MusicalKey(camelotNumber: 11, camelotLetter: 'B', standardName: 'A', pitchClass: 9, isMinor: false),
    MusicalKey(camelotNumber: 12, camelotLetter: 'A', standardName: 'Dbm', pitchClass: 1, isMinor: true),
    MusicalKey(camelotNumber: 12, camelotLetter: 'B', standardName: 'E', pitchClass: 4, isMinor: false),
  ];

  static final Map<String, MusicalKey> _byCamelot = {
    for (final k in allKeys) k.camelot.toUpperCase(): k,
  };

  static const Map<String, String> _enharmonicAliases = {
    'G#M': 'Abm',
    'D#M': 'Ebm',
    'A#M': 'Bbm',
    'C#M': 'Dbm',
    'GBM': 'F#m',
    'C#': 'Db',
    'D#': 'Eb',
    'GB': 'F#',
    'G#': 'Ab',
    'A#': 'Bb',
    'CB': 'B',
  };

  static MusicalKey? fromCamelot(String code) {
    return _byCamelot[code.trim().toUpperCase()];
  }

  static MusicalKey? fromStandard(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final upper = trimmed.toUpperCase();
    final canonical = _enharmonicAliases[upper] ?? trimmed;
    for (final k in allKeys) {
      if (k.standardName.toUpperCase() == canonical.toUpperCase()) {
        return k;
      }
    }
    return null;
  }

  static MusicalKey byNumberAndLetter(int number, String letter) {
    final wrapped = ((number - 1) % 12 + 12) % 12 + 1;
    final upperLetter = letter.toUpperCase();
    return _byCamelot['$wrapped$upperLetter']!;
  }

  /// Returns Same Key, +1 Energy Shift, -1 Energy Shift, and Relative Major/Minor.
  static List<HarmonicMatch> getHarmonicMatches(MusicalKey key) {
    final up = byNumberAndLetter(key.camelotNumber + 1, key.camelotLetter);
    final down = byNumberAndLetter(key.camelotNumber - 1, key.camelotLetter);
    final relative = byNumberAndLetter(
      key.camelotNumber,
      key.camelotLetter == 'A' ? 'B' : 'A',
    );

    return [
      HarmonicMatch(key: key, relation: HarmonicRelation.sameKey),
      HarmonicMatch(key: up, relation: HarmonicRelation.energyUp),
      HarmonicMatch(key: down, relation: HarmonicRelation.energyDown),
      HarmonicMatch(key: relative, relation: HarmonicRelation.relative),
    ];
  }

  static bool areHarmonic(MusicalKey a, MusicalKey b) {
    return getHarmonicMatches(a).any((m) => m.key == b);
  }

  static const List<String> _sharpNotes = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B',
  ];

  static const List<String> _flatNotes = [
    'C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B',
  ];

  static const List<int> _majorIntervals = [0, 2, 4, 5, 7, 9, 11];
  static const List<int> _minorIntervals = [0, 2, 3, 5, 7, 8, 10];

  /// Returns the 7 diatonic scale notes for [key] (Major or Natural Minor).
  static List<String> getScaleNotes(MusicalKey key) {
    final useFlats = key.standardName.contains('b') ||
        key.standardName == 'F' ||
        key.standardName == 'Dm' ||
        key.standardName == 'Gm' ||
        key.standardName == 'Cm' ||
        key.standardName == 'Fm';
    final chromatic = useFlats ? _flatNotes : _sharpNotes;
    final intervals = key.isMinor ? _minorIntervals : _majorIntervals;
    return [
      for (final step in intervals) chromatic[(key.pitchClass + step) % 12],
    ];
  }

  /// Returns 4 pro/creative DJ harmonic mixing moves beyond the basic safe circle.
  static List<CreativeMatch> getCreativeMatches(MusicalKey key) {
    final boost2 = byNumberAndLetter(key.camelotNumber + 2, key.camelotLetter);
    final semitoneUp = byNumberAndLetter(key.camelotNumber + 7, key.camelotLetter);
    final parallel = key.isMinor
        ? byNumberAndLetter(key.camelotNumber + 3, 'B')
        : byNumberAndLetter(key.camelotNumber - 3, 'A');
    final diagonal = key.isMinor
        ? byNumberAndLetter(key.camelotNumber - 1, 'B')
        : byNumberAndLetter(key.camelotNumber + 1, 'A');

    return [
      CreativeMatch(
        key: boost2,
        relation: CreativeRelation.energyBoost2,
        title: '+2 Boost',
        tip: 'Peak-hour lift',
      ),
      CreativeMatch(
        key: semitoneUp,
        relation: CreativeRelation.semitoneLift,
        title: '+1 Semitone',
        tip: 'Dramatic lift',
      ),
      CreativeMatch(
        key: parallel,
        relation: CreativeRelation.parallelMode,
        title: key.isMinor ? 'Parallel Major' : 'Parallel Minor',
        tip: 'Same root bass',
      ),
      CreativeMatch(
        key: diagonal,
        relation: CreativeRelation.diagonalMood,
        title: 'Mood Shift',
        tip: 'Emotional blend',
      ),
    ];
  }

  /// Computes the shortest chromatic distance in semitones `[-6, +6]` and cents
  /// needed to pitch-shift [from] so its tonic aligns with [to].
  static PitchShiftResult calculateShortestPitchShift(
    MusicalKey from,
    MusicalKey to,
  ) {
    var diff = (to.pitchClass - from.pitchClass) % 12;
    if (diff > 6) {
      diff -= 12;
    } else if (diff < -6) {
      diff += 12;
    }
    return PitchShiftResult(
      fromKey: from,
      toKey: to,
      semitones: diff,
      cents: diff * 100,
      isHarmonicMatch: areHarmonic(from, to),
    );
  }

  /// Computes common delay / reverb note division durations in milliseconds.
  static List<DelayTimeEntry> calculateDelayTimes(double bpm) {
    if (bpm <= 0 || !bpm.isFinite) return const [];
    final quarterMs = 60000.0 / bpm;
    return [
      DelayTimeEntry(division: '1/4', label: 'Quarter', milliseconds: quarterMs),
      DelayTimeEntry(division: '1/8', label: 'Eighth', milliseconds: quarterMs / 2),
      DelayTimeEntry(division: '1/8D', label: 'Dotted 8th', milliseconds: quarterMs * 0.75),
      DelayTimeEntry(division: '1/16', label: 'Sixteenth', milliseconds: quarterMs / 4),
      DelayTimeEntry(division: '1/4T', label: 'Quarter Triplet', milliseconds: quarterMs * (2 / 3)),
    ];
  }
}
