/// Firestore database service for CRUD operations
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/disease_model.dart';
import '../models/scan_history_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── User Operations ───────────────────────────────────────

  /// Create or update user document
  Future<void> saveUser(UserModel user) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  /// Get user by UID
  Future<UserModel?> getUser(String uid) async {
    final doc =
        await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  /// Update user fields
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _db.collection(AppConstants.usersCollection).doc(uid).update(data);
  }

  // ─── Scan History Operations ───────────────────────────────

  /// Save scan result
  Future<void> saveScanResult(DiseaseModel disease) async {
    await _db
        .collection(AppConstants.scansCollection)
        .doc(disease.id)
        .set(disease.toMap());
  }

  /// Get scan history for a user
  Future<List<ScanHistoryModel>> getScanHistory(String userId) async {
    final querySnapshot = await _db
        .collection(AppConstants.scansCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('detectedAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => ScanHistoryModel.fromMap(doc.data()))
        .toList();
  }

  /// Get scan history stream
  Stream<List<ScanHistoryModel>> getScanHistoryStream(String userId) {
    return _db
        .collection(AppConstants.scansCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('detectedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ScanHistoryModel.fromMap(doc.data()))
            .toList());
  }

  /// Delete scan result
  Future<void> deleteScan(String scanId) async {
    await _db.collection(AppConstants.scansCollection).doc(scanId).delete();
  }

  /// Get total scans count for a user
  Future<int> getUserScanCount(String userId) async {
    final snapshot = await _db
        .collection(AppConstants.scansCollection)
        .where('userId', isEqualTo: userId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ─── Admin User Management ─────────────────────────────────

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data()))
        .toList();
  }

  /// Stream all users
  Stream<List<UserModel>> getAllUsersStream() {
    return _db
        .collection(AppConstants.usersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  /// Set user role (admin / user)
  Future<void> setUserRole(String uid, String role) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update({
      'role': role,
      'updatedAt': Timestamp.now(),
    });
  }

  /// Check if any admin exists in the system
  Future<bool> adminExists() async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'admin')
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// Get count of all users
  Future<int> getUserCount() async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  /// Get count of admin users
  Future<int> getAdminCount() async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'admin')
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // ─── Block/Unblock Users (Admin) ───────────────────────────

  /// Block a user
  Future<void> blockUser(String uid) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'isBlocked': true, 'updatedAt': Timestamp.now()});
  }

  /// Unblock a user
  Future<void> unblockUser(String uid) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .update({'isBlocked': false, 'updatedAt': Timestamp.now()});
  }

  // ─── Market Prices ────────────────────────────────────────

  /// Save or update market price for a commodity/state
  Future<void> saveMarketPrice({
    required String commodity,
    required String state,
    required double price,
  }) async {
    final docId = '${commodity}_$state'.toLowerCase().replaceAll(' ', '_');
    await _db.collection(AppConstants.marketPricesCollection).doc(docId).set({
      'commodity': commodity,
      'state': state,
      'price': price,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  /// Get all market prices
  Future<List<Map<String, dynamic>>> getMarketPrices() async {
    final snap = await _db
        .collection(AppConstants.marketPricesCollection)
        .orderBy('updatedAt', descending: true)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  /// Stream market prices
  Stream<List<Map<String, dynamic>>> marketPricesStream() {
    return _db
        .collection(AppConstants.marketPricesCollection)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ─── Weather Cache ────────────────────────────────────────

  /// Cache weather data for a user's location
  Future<void> cacheWeather({
    required String userId,
    required String location,
    required double temperature,
    required double humidity,
    required double rainfall,
  }) async {
    await _db
        .collection(AppConstants.weatherCacheCollection)
        .doc(userId)
        .set({
      'userId': userId,
      'location': location,
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'updatedAt': Timestamp.now(),
    });
  }

  /// Get cached weather for user (valid if < 30 mins old)
  Future<Map<String, dynamic>?> getCachedWeather(String userId) async {
    final doc = await _db
        .collection(AppConstants.weatherCacheCollection)
        .doc(userId)
        .get();
    if (!doc.exists || doc.data() == null) return null;

    final data = doc.data()!;
    final updatedAt = (data['updatedAt'] as Timestamp?)?.toDate();
    if (updatedAt == null) return null;

    // Stale if older than 30 minutes
    if (DateTime.now().difference(updatedAt).inMinutes > 30) return null;
    return data;
  }

  // ─── Admin Content (Banners, Guides) ──────────────────────

  /// Save admin banner
  Future<void> saveBanner(Map<String, dynamic> banner) async {
    final id = banner['id'] as String? ?? _db.collection(AppConstants.bannersCollection).doc().id;
    await _db
        .collection(AppConstants.bannersCollection)
        .doc(id)
        .set({...banner, 'id': id, 'updatedAt': Timestamp.now()},
            SetOptions(merge: true));
  }

  /// Get active banners
  Future<List<Map<String, dynamic>>> getActiveBanners() async {
    final snap = await _db
        .collection(AppConstants.bannersCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ─── Analytics (Admin Dashboard) ──────────────────────────

  /// Get total scan count across all users
  Future<int> getTotalScanCount() async {
    final snap = await _db.collection(AppConstants.scansCollection).count().get();
    return snap.count ?? 0;
  }

  /// Get scan counts grouped by disease name (top diseases)
  Future<Map<String, int>> getTopDiseases({int limit = 10}) async {
    final snap = await _db
        .collection(AppConstants.scansCollection)
        .orderBy('detectedAt', descending: true)
        .limit(500)
        .get();

    final Map<String, int> freq = {};
    for (final doc in snap.docs) {
      final name = (doc['name'] as String? ?? 'Unknown').trim();
      freq[name] = (freq[name] ?? 0) + 1;
    }

    // Sort by frequency descending and take top N
    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(limit));
  }

  /// Get recent scans (admin view)
  Future<List<Map<String, dynamic>>> getRecentScans({int limit = 50}) async {
    final snap = await _db
        .collection(AppConstants.scansCollection)
        .orderBy('detectedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  /// Get scans count in last N days
  Future<int> getScansInLastDays(int days) async {
    final since = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: days)));
    final snap = await _db
        .collection(AppConstants.scansCollection)
        .where('detectedAt', isGreaterThanOrEqualTo: since)
        .count()
        .get();
    return snap.count ?? 0;
  }

  /// Get new users in last N days
  Future<int> getNewUsersInLastDays(int days) async {
    final since = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: days)));
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .where('createdAt', isGreaterThanOrEqualTo: since)
        .count()
        .get();
    return snap.count ?? 0;
  }
}
