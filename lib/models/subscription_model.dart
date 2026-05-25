/// Subscription / Freemium model for AgriSmart AI SaaS monetization.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Plan Types ─────────────────────────────────────────────────

enum PlanType { free, monthly, yearly, enterprise }

extension PlanTypeExt on PlanType {
  String get id {
    switch (this) {
      case PlanType.free:
        return 'free';
      case PlanType.monthly:
        return 'monthly';
      case PlanType.yearly:
        return 'yearly';
      case PlanType.enterprise:
        return 'enterprise';
    }
  }

  String get label {
    switch (this) {
      case PlanType.free:
        return 'Free';
      case PlanType.monthly:
        return 'Monthly Premium';
      case PlanType.yearly:
        return 'Yearly Premium';
      case PlanType.enterprise:
        return 'Enterprise';
    }
  }

  static PlanType fromId(String id) {
    switch (id) {
      case 'monthly':
        return PlanType.monthly;
      case 'yearly':
        return PlanType.yearly;
      case 'enterprise':
        return PlanType.enterprise;
      default:
        return PlanType.free;
    }
  }
}

// ─── Subscription Plan definition ───────────────────────────────

class SubscriptionPlan {
  final String planId;
  final String name;
  final double price; // INR per cycle
  final int scanLimit; // -1 = unlimited
  final int dailyScanLimit; // per-day cap (-1 = unlimited)
  final List<String> features;
  final bool isPopular;
  final String billingCycle; // 'monthly', 'yearly', 'lifetime'

  const SubscriptionPlan({
    required this.planId,
    required this.name,
    required this.price,
    required this.scanLimit,
    required this.dailyScanLimit,
    required this.features,
    this.isPopular = false,
    required this.billingCycle,
  });

  factory SubscriptionPlan.fromMap(Map<String, dynamic> m) {
    return SubscriptionPlan(
      planId: m['planId'] ?? '',
      name: m['name'] ?? '',
      price: (m['price'] as num?)?.toDouble() ?? 0,
      scanLimit: m['scanLimit'] ?? 5,
      dailyScanLimit: m['dailyScanLimit'] ?? 5,
      features: List<String>.from(m['features'] ?? []),
      isPopular: m['isPopular'] ?? false,
      billingCycle: m['billingCycle'] ?? 'monthly',
    );
  }

  Map<String, dynamic> toMap() => {
        'planId': planId,
        'name': name,
        'price': price,
        'scanLimit': scanLimit,
        'dailyScanLimit': dailyScanLimit,
        'features': features,
        'isPopular': isPopular,
        'billingCycle': billingCycle,
      };

  bool get isUnlimited => scanLimit == -1;
  bool get isDailyUnlimited => dailyScanLimit == -1;

  // ─── Static Predefined Plans ─────────────────────────────────

  static const SubscriptionPlan freePlan = SubscriptionPlan(
    planId: 'free',
    name: 'Free',
    price: 0,
    scanLimit: 150,  // 150 total scans
    dailyScanLimit: 5, // 5 per day
    features: [
      '5 AI scans/day',
      'Basic crop detection',
      'Weather forecast',
      'Crop calendar',
      'Community support',
    ],
    billingCycle: 'forever',
  );

  static const SubscriptionPlan monthlyPlan = SubscriptionPlan(
    planId: 'monthly',
    name: 'Premium Monthly',
    price: 199, // ₹199/month
    scanLimit: -1,
    dailyScanLimit: -1,
    features: [
      'Unlimited AI scans',
      'Advanced disease detection',
      'Fertilizer advice',
      'Organic alternatives',
      'Soil analysis',
      'Market prices',
      'Priority support',
      'PDF reports',
    ],
    isPopular: true,
    billingCycle: 'monthly',
  );

  static const SubscriptionPlan yearlyPlan = SubscriptionPlan(
    planId: 'yearly',
    name: 'Premium Yearly',
    price: 1499, // ₹1499/year (~₹125/month — 37% off)
    scanLimit: -1,
    dailyScanLimit: -1,
    features: [
      'Everything in Monthly',
      '37% discount vs monthly',
      'Advanced soil analytics',
      'Crop export reports',
      'Premium crop calendar',
      'Offline scan history',
      'Dedicated support',
    ],
    billingCycle: 'yearly',
  );

  static const SubscriptionPlan enterprisePlan = SubscriptionPlan(
    planId: 'enterprise',
    name: 'Enterprise / B2B',
    price: 9999,
    scanLimit: -1,
    dailyScanLimit: -1,
    features: [
      'Unlimited everything',
      'Government analytics dashboard',
      'Data licensing',
      'API access',
      'Custom integrations',
      'Dedicated account manager',
      'White-label option',
    ],
    billingCycle: 'yearly',
  );

  static List<SubscriptionPlan> get allPlans =>
      [freePlan, monthlyPlan, yearlyPlan, enterprisePlan];
}

// ─── User Subscription State ────────────────────────────────────

class UserSubscription {
  final String userId;
  final PlanType planType;
  final DateTime startDate;
  final DateTime? expiryDate;
  final bool isActive;
  final int scansUsedToday;
  final int totalScansUsed;
  final DateTime lastScanDate;
  final String? transactionId;
  final String paymentMethod; // 'free', 'razorpay', 'appstore', 'playstore'

  UserSubscription({
    required this.userId,
    required this.planType,
    required this.startDate,
    this.expiryDate,
    this.isActive = true,
    this.scansUsedToday = 0,
    this.totalScansUsed = 0,
    DateTime? lastScanDate,
    this.transactionId,
    this.paymentMethod = 'free',
  }) : lastScanDate = lastScanDate ?? DateTime.now();

  bool get isPremium =>
      planType == PlanType.monthly ||
      planType == PlanType.yearly ||
      planType == PlanType.enterprise;

  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  bool get isValid => isActive && !isExpired;

  SubscriptionPlan get plan {
    switch (planType) {
      case PlanType.monthly:
        return SubscriptionPlan.monthlyPlan;
      case PlanType.yearly:
        return SubscriptionPlan.yearlyPlan;
      case PlanType.enterprise:
        return SubscriptionPlan.enterprisePlan;
      default:
        return SubscriptionPlan.freePlan;
    }
  }

  /// Whether user can perform another scan today
  bool get canScan {
    if (isPremium && isValid) return true;
    // Free: check daily limit and reset if new day
    if (!_isSameDay(lastScanDate, DateTime.now())) return true; // new day
    return scansUsedToday < plan.dailyScanLimit;
  }

  int get remainingScansToday {
    if (isPremium && isValid) return -1; // unlimited
    if (!_isSameDay(lastScanDate, DateTime.now())) return plan.dailyScanLimit;
    return (plan.dailyScanLimit - scansUsedToday).clamp(0, plan.dailyScanLimit);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  factory UserSubscription.free(String userId) => UserSubscription(
        userId: userId,
        planType: PlanType.free,
        startDate: DateTime.now(),
      );

  factory UserSubscription.fromMap(Map<String, dynamic> m) {
    return UserSubscription(
      userId: m['userId'] ?? '',
      planType: PlanTypeExt.fromId(m['planType'] ?? 'free'),
      startDate: (m['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiryDate: (m['expiryDate'] as Timestamp?)?.toDate(),
      isActive: m['isActive'] ?? true,
      scansUsedToday: m['scansUsedToday'] ?? 0,
      totalScansUsed: m['totalScansUsed'] ?? 0,
      lastScanDate: (m['lastScanDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      transactionId: m['transactionId'],
      paymentMethod: m['paymentMethod'] ?? 'free',
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'planType': planType.id,
        'startDate': Timestamp.fromDate(startDate),
        'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
        'isActive': isActive,
        'scansUsedToday': scansUsedToday,
        'totalScansUsed': totalScansUsed,
        'lastScanDate': Timestamp.fromDate(lastScanDate),
        'transactionId': transactionId,
        'paymentMethod': paymentMethod,
      };

  UserSubscription copyWith({
    PlanType? planType,
    DateTime? expiryDate,
    bool? isActive,
    int? scansUsedToday,
    int? totalScansUsed,
    DateTime? lastScanDate,
    String? transactionId,
    String? paymentMethod,
  }) {
    return UserSubscription(
      userId: userId,
      planType: planType ?? this.planType,
      startDate: startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      scansUsedToday: scansUsedToday ?? this.scansUsedToday,
      totalScansUsed: totalScansUsed ?? this.totalScansUsed,
      lastScanDate: lastScanDate ?? this.lastScanDate,
      transactionId: transactionId ?? this.transactionId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

// ─── Revenue Event (Firestore revenue_events collection) ─────────

class RevenueEvent {
  final String eventId;
  final String userId;
  final String planId;
  final double amount;
  final String currency;
  final String paymentMethod;
  final DateTime createdAt;
  final bool isRefunded;

  RevenueEvent({
    required this.eventId,
    required this.userId,
    required this.planId,
    required this.amount,
    this.currency = 'INR',
    required this.paymentMethod,
    DateTime? createdAt,
    this.isRefunded = false,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RevenueEvent.fromMap(Map<String, dynamic> m) => RevenueEvent(
        eventId: m['eventId'] ?? '',
        userId: m['userId'] ?? '',
        planId: m['planId'] ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        currency: m['currency'] ?? 'INR',
        paymentMethod: m['paymentMethod'] ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isRefunded: m['isRefunded'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'userId': userId,
        'planId': planId,
        'amount': amount,
        'currency': currency,
        'paymentMethod': paymentMethod,
        'createdAt': Timestamp.fromDate(createdAt),
        'isRefunded': isRefunded,
      };
}
