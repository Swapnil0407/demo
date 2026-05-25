/// Subscription state provider — exposes plan, quota, and upgrade actions.
library;

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/subscription_model.dart';
import '../services/subscription_service.dart';

class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionService _service = SubscriptionService();

  UserSubscription? _subscription;
  ScanQuotaResult? _quotaResult;
  bool _isLoading = false;
  String? _error;

  StreamSubscription<UserSubscription>? _subStream;

  // ─── Getters ─────────────────────────────────────────────────

  UserSubscription? get subscription => _subscription;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isPremium => _subscription?.isPremium == true && _subscription!.isValid;
  bool get canScan => _quotaResult?.allowed ?? true;
  int get scansUsedToday => _quotaResult?.scansUsed ?? 0;
  int get scanLimit => _quotaResult?.scanLimit ?? 5;
  int get remainingScans => _quotaResult?.remaining ?? 5;
  String? get quotaBlockReason => canScan ? null : _quotaResult?.reason;

  PlanType get planType => _subscription?.planType ?? PlanType.free;
  SubscriptionPlan get currentPlan => _subscription?.plan ?? SubscriptionPlan.freePlan;

  String? _currentUserId;
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // ─── Initialization ──────────────────────────────────────────

  /// Load subscription and start real-time listener
  Future<void> initialize(String userId) async {
    if (_isInitialized && _currentUserId == userId) return;
    _currentUserId = userId;
    _isInitialized = true;
    _setLoading(true);
    try {
      _subscription = await _service.getUserSubscription(userId);
      _quotaResult = await _service.checkScanQuota(userId);
      notifyListeners();

      // Real-time updates
      _subStream?.cancel();
      _subStream = _service.subscriptionStream(userId).listen((sub) {
        _subscription = sub;
        _refreshQuota(userId);
        notifyListeners();
      });
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Reset on logout
  void reset() {
    _subStream?.cancel();
    _subscription = null;
    _quotaResult = null;
    _currentUserId = null;
    _isInitialized = false;
    notifyListeners();
  }

  /// Refresh quota check (call before each scan)
  Future<void> _refreshQuota(String userId) async {
    _quotaResult = await _service.checkScanQuota(userId);
    notifyListeners();
  }

  Future<void> refreshQuota(String userId) => _refreshQuota(userId);

  // ─── Scan recording ──────────────────────────────────────────

  /// Record a completed scan (increments quota counter)
  Future<void> recordScan(String userId) async {
    await _service.recordScan(userId);
    await _refreshQuota(userId);
  }

  // ─── Upgrade ─────────────────────────────────────────────────

  /// Activate premium after payment gateway callback
  Future<bool> activatePremium({
    required String userId,
    required PlanType planType,
    required String transactionId,
    String paymentMethod = 'razorpay',
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _service.activatePremium(
        userId: userId,
        planType: planType,
        transactionId: transactionId,
        paymentMethod: paymentMethod,
      );
      _subscription = await _service.getUserSubscription(userId);
      _quotaResult = await _service.checkScanQuota(userId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Activation failed: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cancel subscription
  Future<bool> cancelSubscription(String userId) async {
    _setLoading(true);
    try {
      await _service.cancelSubscription(userId);
      _subscription = UserSubscription.free(userId);
      _quotaResult = await _service.checkScanQuota(userId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Cancellation failed: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Admin analytics ─────────────────────────────────────────

  Future<int> getPremiumCount() => _service.getPremiumSubscriberCount();
  Future<double> getTotalRevenue() => _service.getTotalRevenue();
  Future<Map<String, double>> getMonthlyRevenue() => _service.getMonthlyRevenue();

  // ─── Helpers ─────────────────────────────────────────────────

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _subStream?.cancel();
    super.dispose();
  }
}
