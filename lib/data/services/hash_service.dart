import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../core/errors/failures.dart';

/// Computes SHA-256 hashes for evidence integrity (Module 9).
/// Hashing is done locally on the device before/after upload so the
/// hash proves the file was not altered.
class HashService {
  const HashService();

  /// Streams the file through the SHA-256 digest to avoid loading large
  /// videos fully into memory.
  Future<String> hashFile(File file) async {
    try {
      final digest = await sha256.bind(file.openRead()).first;
      return digest.toString();
    } catch (e) {
      throw StorageException('Failed to hash evidence file: $e');
    }
  }

  /// Convenience for already-loaded bytes (e.g. small images).
  String hashBytes(List<int> bytes) => sha256.convert(bytes).toString();
}
