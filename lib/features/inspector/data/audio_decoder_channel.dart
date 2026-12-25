import 'dart:typed_data';

import 'package:flutter/services.dart';

class AudioMetadata {
  const AudioMetadata({
    required this.codec,
    required this.sampleRate,
    required this.channels,
    required this.durationMs,
    required this.fileSizeBytes,
    this.title,
    this.artist,
    this.bitrateKbps,
    this.coverArtBytes,
  });

  final String? title;
  final String? artist;
  final String codec;
  final int? bitrateKbps;
  final int sampleRate;
  final int channels;
  final int durationMs;
  final int fileSizeBytes;
  final Uint8List? coverArtBytes;

  String get qualityLabel {
    final c = codec.toUpperCase();
    if (c.contains('FLAC') || c.contains('WAV') || c.contains('ALAC') || c.contains('PCM')) {
      return 'Lossless';
    }
    if (bitrateKbps != null && bitrateKbps! >= 300) {
      return 'High 320 kbps';
    }
    return 'Compressed';
  }

  factory AudioMetadata.fromMap(Map<Object?, Object?> map) {
    return AudioMetadata(
      title: map['title'] as String?,
      artist: map['artist'] as String?,
      codec: (map['codec'] as String?) ?? 'unknown',
      bitrateKbps: (map['bitrateKbps'] as num?)?.toInt(),
      sampleRate: (map['sampleRate'] as num?)?.toInt() ?? 44100,
      channels: (map['channels'] as num?)?.toInt() ?? 2,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      fileSizeBytes: (map['fileSizeBytes'] as num?)?.toInt() ?? 0,
      coverArtBytes: map['coverArtBytes'] as Uint8List?,
    );
  }
}

class NativeDecodeResult {
  const NativeDecodeResult({
    required this.durationMs,
    required this.sampleRate,
    required this.onsetEnvelope,
    required this.envelopeRateHz,
  });

  final int durationMs;
  final int sampleRate;
  final Float32List onsetEnvelope;
  final double envelopeRateHz;

  factory NativeDecodeResult.fromMap(Map<Object?, Object?> map) {
    final rawEnv = map['onsetEnvelope'];
    final Float32List env;
    if (rawEnv is Float32List) {
      env = rawEnv;
    } else if (rawEnv is List) {
      env = Float32List.fromList(
        rawEnv.map((e) => (e as num).toDouble()).toList(),
      );
    } else {
      env = Float32List(0);
    }

    return NativeDecodeResult(
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      sampleRate: (map['sampleRate'] as num?)?.toInt() ?? 11025,
      onsetEnvelope: env,
      envelopeRateHz: (map['envelopeRateHz'] as num?)?.toDouble() ?? 100.0,
    );
  }
}

class DecodeProgressEvent {
  const DecodeProgressEvent({required this.progress, required this.stage});

  final double progress;
  final String stage; // 'decoding' | 'completed' | 'cancelled' | 'error'

  factory DecodeProgressEvent.fromMap(Map<Object?, Object?> map) {
    return DecodeProgressEvent(
      progress: ((map['progress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      stage: (map['stage'] as String?) ?? 'decoding',
    );
  }
}

class AudioDecoderChannel {
  static const MethodChannel _methodChannel = MethodChannel('com.djneed.app/decoder');
  static const EventChannel _eventChannel = EventChannel('com.djneed.app/decoder_progress');

  Stream<DecodeProgressEvent> get progressStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return DecodeProgressEvent.fromMap(event);
      }
      return const DecodeProgressEvent(progress: 0, stage: 'decoding');
    });
  }

  Future<AudioMetadata> readMetadata(String path) async {
    final result = await _methodChannel.invokeMapMethod<Object?, Object?>(
      'readMetadata',
      {'path': path},
    );
    if (result == null) {
      throw PlatformException(
        code: 'EMPTY_METADATA',
        message: 'Native decoder returned empty metadata.',
      );
    }
    return AudioMetadata.fromMap(result);
  }

  Future<NativeDecodeResult> analyzeFile(
    String path, {
    int targetSampleRate = 11025,
  }) async {
    final result = await _methodChannel.invokeMapMethod<Object?, Object?>(
      'analyzeFile',
      {
        'path': path,
        'targetSampleRate': targetSampleRate,
      },
    );
    if (result == null) {
      throw PlatformException(
        code: 'EMPTY_RESULT',
        message: 'Native decoder returned empty analysis result.',
      );
    }
    return NativeDecodeResult.fromMap(result);
  }

  Future<void> cancelAnalysis() async {
    await _methodChannel.invokeMethod<void>('cancelAnalysis');
  }
}
