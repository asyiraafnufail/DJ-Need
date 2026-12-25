import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Computes a fast deterministic SHA-256 fingerprint using:
/// file size (8 bytes, big-endian) + first 64 KB + last 64 KB.
abstract final class HashUtils {
  static const int _sampleSize = 64 * 1024;

  static Future<String> computeFastHash(String filePath) async {
    final file = File(filePath);
    final length = await file.length();
    final raf = await file.open(mode: FileMode.read);

    try {
      final builder = BytesBuilder(copy: false);

      // 8-byte big-endian file size
      final sizeBytes = ByteData(8)..setUint64(0, length, Endian.big);
      builder.add(sizeBytes.buffer.asUint8List());

      if (length <= _sampleSize * 2) {
        final allBytes = await raf.read(length);
        builder.add(allBytes);
      } else {
        final head = await raf.read(_sampleSize);
        builder.add(head);

        await raf.setPosition(length - _sampleSize);
        final tail = await raf.read(_sampleSize);
        builder.add(tail);
      }

      return sha256.convert(builder.takeBytes()).toString();
    } finally {
      await raf.close();
    }
  }
}
