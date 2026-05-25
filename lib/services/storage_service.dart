/// Firebase Storage service for image uploads
library;

import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../utils/constants.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  /// Upload profile image and return download URL
  Future<String> uploadProfileImage({
    required String userId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final ref = _storage
        .ref()
        .child(AppConstants.profileImagesPath)
        .child('$userId/$fileName');

    final uploadTask = await ref.putData(
      imageBytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await uploadTask.ref.getDownloadURL();
  }

  /// Upload scan image and return download URL
  /// Returns null if upload fails (non-critical)
  Future<String?> uploadScanImage({
    required String userId,
    required Uint8List imageBytes,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.scanImagesPath)
          .child('$userId/$fileName');

      final uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      // Storage upload failed - return null
      // Disease detection can still work without storing the image
      debugPrint('Storage upload failed: $e');
      return null;
    }
  }

  /// Delete image from storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Image may already be deleted
    }
  }
}
