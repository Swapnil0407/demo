/// Disease detection state provider
library;

import 'package:flutter/foundation.dart';
import '../models/disease_model.dart';
import '../services/ml_service.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';

class DiseaseProvider extends ChangeNotifier {
  final MLService _mlService = MLService();
  final StorageService _storageService = StorageService();
  final FirestoreService _firestoreService = FirestoreService();

  DiseaseModel? _detectionResult;
  bool _isProcessing = false;
  String? _errorMessage;

  // Getters
  DiseaseModel? get detectionResult => _detectionResult;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  /// Initialize ML model
  Future<void> initialize() async {
    await _mlService.loadModel();
  }

  /// Process image for disease detection
  Future<DiseaseModel?> processImage({
    required Uint8List imageBytes,
    required String userId,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    _detectionResult = null;
    notifyListeners();

    try {
      // Try to upload image to Firebase Storage (optional)
      String? imageUrl;
      try {
        imageUrl = await _storageService.uploadScanImage(
          userId: userId,
          imageBytes: imageBytes,
        );
      } catch (storageError) {
        // Storage failed but continue with detection
        debugPrint('Storage upload failed, continuing without URL: $storageError');
      }

      // Run ML detection (works even without storage URL)
      final result = await _mlService.detectDisease(
        imageBytes: imageBytes,
        imageUrl: imageUrl ?? 'local_image',
        userId: userId,
      );

      // Save result to Firestore
      try {
        await _firestoreService.saveScanResult(result);
      } catch (firestoreError) {
        // Firestore save failed but show result anyway
        debugPrint('Firestore save failed: $firestoreError');
      }

      _detectionResult = result;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Failed to process image: ${e.toString()}';
      notifyListeners();
      return null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Clear current result
  void clearResult() {
    _detectionResult = null;
    _errorMessage = null;
    notifyListeners();
  }
}
