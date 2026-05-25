/// Subscription Service — Freemium + SaaS scan quota enforcement.
/// Handles: free scan limits, premium upgrades, revenue tracking,
///          offline quota caching via shared_preferences.
library;

import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/subscription_model.dart';
import '../utils/constants.dart';

void _log(String tag, String msg) => developer.log(msg, name: 'Subscription.$tag');

class SubscriptionService {
  static final SubscriptionService _instance = SubscriptionService._internal();
  factory SubscriptionService() => _instance;
  SubscriptionService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Read user subscription ──────────────────────────────────

  /// Fetch subscription from Firestore (or return free default)
  Future<UserSubscription> getUserSubscription(String userId) async {
    try {
      final doc = await _db
          .collection(AppConstants.subscriptionsCollection)
          .doc(userId)
          .get();
      if (doc.exists && doc.data() != null) {
        final sub = UserSubscription.fromMap(doc.data()!);
        await _cacheLocally(sub);
        return sub;
      }
    } catch (e) {
      _log('get', 'Firestore unavailable, reading cache: $e');
      final cached = await _readCached(userId);
      if (cached != null) return cached;
    }
    return UserSubscription.free(userId);
  }

  /// Stream subscription changes in real-time
  Stream<UserSubscription> subscriptionStream(String userId) {
    return _db
        .collection(AppConstants.subscriptionsCollection)
        .doc(userId)
        .snapshots()
        .map((snap) {
      if (snap.exists && snap.data() != null) {
        return UserSubscription.fromMap(snap.data()!);
      }
      return UserSubscription.free(userId);
    });
  }

  // ─── Scan quota enforcement ──────────────────────────────────

  /// Check if user can perform a scan (respects free daily limit)
  Future<ScanQuotaResult> checkScanQuota(String userId) async {
    final sub = await getUserSubscription(userId);

    if (sub.isPremium && sub.isValid) {
      return ScanQuotaResult(allowed: true, subscription: sub, reason: 'Premium');
    }

    // Free user — check daily limit
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final lastDate = prefs.getString(AppConstants.lastScanDateKey) ?? '';
    int used = 0;

    if (lastDate == today) {
      used = prefs.getInt(AppConstants.scansUsedTodayKey) ?? 0;
    } else {
      // New day — reset counter
      await prefs.setString(AppConstants.lastScanDateKey, today);
      await prefs.setInt(AppConstants.scansUsedTodayKey, 0);
    }

    final limit = AppConstants.freeScansPerDay;
    if (used >= limit) {
      return ScanQuotaResult(
        allowed: false,
        subscription: sub,
        reason: 'Daily free limit reached ($limit scans/day). Upgrade to Premium for unlimited scans.',
        scansUsed: used,
        scanLimit: limit,
      );
    }
    return ScanQuotaResult(
      allowed: true,
      subscription: sub,
      scansUsed: used,
      scanLimit: limit,
    );
  }

  /// Increment scan counter after successful scan
  Future<void> recordScan(String userId) async {
    // Local cache increment
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final lastDate = prefs.getString(AppConstants.lastScanDateKey) ?? '';
    int used = 0;
    if (lastDate == today) {
      used = prefs.getInt(AppConstants.scansUsedTodayKey) ?? 0;
    }
    await prefs.setString(AppConstants.lastScanDateKey, today);
    await prefs.setInt(AppConstants.scansUsedTodayKey, used + 1);

    // Firestore update (non-blocking)
    _db
        .collection(AppConstants.subscriptionsCollection)
        .doc(userId)
        .set({
          'scansUsedToday': FieldValue.increment(1),
          'totalScansUsed': FieldValue.increment(1),
          'lastScanDate': Timestamp.now(),
          'userId': userId,
        }, SetOptions(merge: true))
        .catchError((e) => _log('recordScan', 'Firestore error (non-fatal): $e'));
  }

  // ─── Subscription management (admin / payment gateway) ───────

  /// Grant premium subscription (call after payment verification)
  Future<void> activatePremium({
    required String userId,
    required PlanType planType,
    required String transactionId,
    String paymentMethod = 'razorpay',
  }) async {
    final plan = planType == PlanType.monthly
        ? SubscriptionPlan.monthlyPlan
        : planType == PlanType.yearly
            ? SubscriptionPlan.yearlyPlan
            : SubscriptionPlan.enterprisePlan;

    final now = DateTime.now();
    final expiry = planType == PlanType.monthly
        ? now.add(const Duration(days: 31))
        : now.add(const Duration(days: 366));

    final sub = UserSubscription(
      userId: userId,
      planType: planType,
      startDate: now,
      expiryDate: expiry,
      isActive: true,
      transactionId: transactionId,
      paymentMethod: paymentMethod,
    );

    await _db
        .collection(AppConstants.subscriptionsCollection)
        .doc(userId)
        .set(sub.toMap());

    // Update user's subscriptionType field
    await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .update({'subscriptionType': planType.id, 'updatedAt': Timestamp.now()});

    // Record revenue event
    await _recordRevenue(
      userId: userId,
      planId: plan.planId,
      amount: plan.price,
      transactionId: transactionId,
      paymentMethod: paymentMethod,
    );

    await _cacheLocally(sub);
    _log('activate', '✅ Premium activated for $userId: ${planType.id}');
  }

  /// Cancel / expire subscription
  Future<void> cancelSubscription(String userId) async {
    await _db
        .collection(AppConstants.subscriptionsCollection)
        .doc(userId)
        .update({'isActive': false, 'updatedAt': Timestamp.now()});
    await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .update({'subscriptionType': 'free', 'updatedAt': Timestamp.now()});
    _log('cancel', 'Subscription cancelled for $userId');
  }

  // ─── Revenue tracking ────────────────────────────────────────

  Future<void> _recordRevenue({
    required String userId,
    required String planId,
    required double amount,
    required String transactionId,
    String paymentMethod = 'razorpay',
  }) async {
    final event = RevenueEvent(
      eventId: transactionId,
      userId: userId,
      planId: planId,
      amount: amount,
      paymentMethod: paymentMethod,
    );
    await _db
        .collection(AppConstants.revenueEventsCollection)
        .doc(transactionId)
        .set(event.toMap());
    _log('revenue', '💰 Revenue event recorded: ₹$amount for $planId');
  }

  /// Get total revenue (admin)
  Future<double> getTotalRevenue() async {
    final snap = await _db
        .collection(AppConstants.revenueEventsCollection)
        .where('isRefunded', isEqualTo: false)
        .get();
    return snap.docs.fold<double>(
        0, (total, doc) => total + ((doc['amount'] as num?)?.toDouble() ?? 0));
  }

  /// Get revenue events stream (admin analytics)
  Stream<List<RevenueEvent>> revenueStream() {
    return _db
        .collection(AppConstants.revenueEventsCollection)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => RevenueEvent.fromMap(d.data())).toList());
  }

  /// Get monthly revenue totals for chart
  Future<Map<String, double>> getMonthlyRevenue() async {
    final snap = await _db
        .collection(AppConstants.revenueEventsCollection)
        .where('isRefunded', isEqualTo: false)
        .orderBy('createdAt', descending: false)
        .get();

    final Map<String, double> monthly = {};
    for (final doc in snap.docs) {
      final event = RevenueEvent.fromMap(doc.data());
      final key =
          '${event.createdAt.year}-${event.createdAt.month.toString().padLeft(2, '0')}';
      monthly[key] = (monthly[key] ?? 0) + event.amount;
    }
    return monthly;
  }

  /// Count premium subscribers
  Future<int> getPremiumSubscriberCount() async {
    final snap = await _db
        .collection(AppConstants.subscriptionsCollection)
        .where('isActive', isEqualTo: true)
        .where('planType', whereNotIn: ['free']).get();
    return snap.docs.length;
  }

  // ─── Local caching helpers ───────────────────────────────────

  Future<void> _cacheLocally(UserSubscription sub) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Store essential fields as simple prefs
      await prefs.setString('${AppConstants.subscriptionCacheKey}_planType', sub.planType.id);
      await prefs.setBool('${AppConstants.subscriptionCacheKey}_isActive', sub.isActive);
      if (sub.expiryDate != null) {
        await prefs.setString(
            '${AppConstants.subscriptionCacheKey}_expiry',
            sub.expiryDate!.toIso8601String());
      }
      _log('cache', 'Subscription cached locally');
    } catch (_) {}
  }

  Future<UserSubscription?> _readCached(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final planId =
          prefs.getString('${AppConstants.subscriptionCacheKey}_planType') ?? 'free';
      final isActive =
          prefs.getBool('${AppConstants.subscriptionCacheKey}_isActive') ?? true;
      final expiryStr =
          prefs.getString('${AppConstants.subscriptionCacheKey}_expiry');
      final expiry = expiryStr != null ? DateTime.tryParse(expiryStr) : null;

      return UserSubscription(
        userId: userId,
        planType: PlanTypeExt.fromId(planId),
        startDate: DateTime.now(),
        expiryDate: expiry,
        isActive: isActive,
      );
    } catch (_) {
      return null;
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}

// ─── Quota check result ──────────────────────────────────────────

class ScanQuotaResult {
  final bool allowed;
  final UserSubscription subscription;
  final String? reason;
  final int scansUsed;
  final int scanLimit;

  const ScanQuotaResult({
    required this.allowed,
    required this.subscription,
    this.reason,
    this.scansUsed = 0,
    this.scanLimit = 5,
  });

  int get remaining => (scanLimit - scansUsed).clamp(0, scanLimit);
}
