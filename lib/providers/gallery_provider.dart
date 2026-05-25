/// Gallery provider for scan history
library;

import 'package:flutter/material.dart';
import '../models/scan_history_model.dart';
import '../services/firestore_service.dart';

class GalleryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ScanHistoryModel> _scanHistory = [];
  bool _isLoading = false;

  // Getters
  List<ScanHistoryModel> get scanHistory => _scanHistory;
  bool get isLoading => _isLoading;

  /// Load scan history for user
  Future<void> loadHistory(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _scanHistory = await _firestoreService.getScanHistory(userId);
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete scan entry
  Future<void> deleteScan(String scanId) async {
    try {
      await _firestoreService.deleteScan(scanId);
      _scanHistory.removeWhere((scan) => scan.id == scanId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting scan: $e');
    }
  }
}
