import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../../core/errors/failures.dart';

/// Wrapper around Firebase Storage (Modules 6, 8, 12).
/// Exposes upload-with-progress and returns the public download URL.
class StorageService {
  StorageService(this._storage);
  final FirebaseStorage _storage;

  /// Uploads [file] to [path] and returns its download URL.
  /// [onProgress] reports a 0.0–1.0 fraction for the Upload Progress screen.
  Future<String> uploadFile(
    File file,
    String path, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final ref = _storage.ref(path);
      final task = ref.putFile(file);

      if (onProgress != null) {
        task.snapshotEvents.listen((snapshot) {
          if (snapshot.totalBytes > 0) {
            onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
          }
        });
      }

      final snapshot = await task;
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException(
        e.message ?? 'Failed to upload file.',
        e.code,
      );
    }
  }

  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } on FirebaseException catch (e) {
      throw StorageException(e.message ?? 'Failed to delete file.', e.code);
    }
  }
}
