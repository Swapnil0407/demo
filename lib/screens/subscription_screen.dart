/// Subscription / Upgrade Screen — Freemium to Premium conversion UI.
/// Shows plan comparison, pricing, and simulates payment gateway.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../models/subscription_model.dart';
import '../providers/auth_provider.dart';
import '../providers/subscription_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with SingleTickerProviderStateMixin {
  PlanType _selected = PlanType.yearly; // default highlight
  bool _processing = false;

  // Plans to display (skip free in upgrade screen)
  final List<SubscriptionPlan> _plans = [
    SubscriptionPlan.monthlyPlan,
    SubscriptionPlan.yearlyPlan,
  ];

  // ── Razorpay ─────────────────────────────────────────────────────────────
  // Replace with your live key from https://dashboard.razorpay.com
  static const _rzpKey = 'rzp_test_YOUR_KEY_HERE';
  late final Razorpay _razorpay;
  String? _pendingUserId;
  PlanType? _pendingPlanType;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final auth = context.read<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryGreenDark,
                  AppTheme.primaryGreen,
                  Color(0xFF388E3C),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            'Upgrade to Premium',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 44),
                      ],
                    ),
                  ),
                ),

                // Hero
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
                    child: Column(
                      children: [
                        const Icon(Icons.agriculture_rounded,
                            size: 72, color: Colors.white),
                        const SizedBox(height: 12),
                        Text(
                          'Grow Smarter with AI',
                          style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Unlimited AI scans, advanced disease detection,\nfertilizer guidance & more.',
                          style: GoogleFonts.lato(
                              fontSize: 14,
                              color: Colors.white70,
                              height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                // Plan cards
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: _plans
                          .map((plan) => _buildPlanCard(plan, isDark))
                          .toList(),
                    ),
                  ),
                ),

                // Feature comparison
                SliverToBoxAdapter(
                  child: _buildFeatureComparison(),
                ),

                // CTA button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: _processing || sub.isLoading
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : sub.isPremium
                            ? _OwnedBadge(
                                plan: sub.currentPlan,
                                onCancel: () => _cancelPlan(sub, auth.uid!),
                              )
                            : CustomButton(
                                text:
                                    'Get ${_selectedPlan.name} — ₹${_selectedPlan.price.toInt()}',
                                onPressed: () =>
                                    _subscribe(sub, auth.uid ?? ''),
                                icon: Icons.lock_open_rounded,
                              ),
                  ),
                ),

                // Disclaimer
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                    child: Text(
                      'Subscription auto-renews unless cancelled. Billing via Razorpay / Google Play.\n'
                      'Cancel anytime from Profile → Subscription.',
                      style: GoogleFonts.lato(
                          fontSize: 11, color: Colors.white60, height: 1.6),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SubscriptionPlan get _selectedPlan {
    return _plans.firstWhere((p) => p.planId == _selected.id,
        orElse: () => SubscriptionPlan.yearlyPlan);
  }

  Widget _buildPlanCard(SubscriptionPlan plan, bool isDark) {
    final isSelected = plan.planId == _selected.id;
    return GestureDetector(
      onTap: () => setState(
          () => _selected = PlanTypeExt.fromId(plan.planId)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (plan.isPopular)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('MOST POPULAR',
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.black)),
                    ),
                  if (plan.planId == 'yearly')
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('SAVE 37%',
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.green[800])),
                    ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      key: ValueKey(isSelected),
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : Colors.white60,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                plan.name,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppTheme.primaryGreenDark : Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '₹${plan.price.toInt()}',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? AppTheme.primaryGreen
                            : Colors.white,
                      ),
                    ),
                    TextSpan(
                      text:
                          ' / ${plan.billingCycle == 'monthly' ? 'month' : 'year'}',
                      style: GoogleFonts.lato(
                        fontSize: 14,
                        color: isSelected ? Colors.grey : Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              if (plan.planId == 'yearly')
                Text(
                  '≈ ₹125/month',
                  style: GoogleFonts.lato(
                      fontSize: 12,
                      color: isSelected
                          ? Colors.green[600]
                          : Colors.white54),
                ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: plan.features
                    .take(4)
                    .map((f) => _featureChip(f, isSelected))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureChip(String text, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: selected
            ? AppTheme.primaryGreen.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded,
              size: 13,
              color: selected ? AppTheme.primaryGreen : Colors.white70),
          const SizedBox(width: 4),
          Text(text,
              style: GoogleFonts.lato(
                  fontSize: 12,
                  color: selected ? AppTheme.primaryGreenDark : Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildFeatureComparison() {
    final rows = [
      ['AI Disease Detection', '5/day', 'Unlimited'],
      ['Fertilizer Advice', '✗', '✓'],
      ['Organic Alternatives', '✗', '✓'],
      ['Soil Analysis', 'Basic', 'Advanced'],
      ['PDF Reports', '✗', '✓'],
      ['Market Prices', '✓', '✓'],
      ['Crop Calendar', '✓', '✓'],
      ['Priority Support', '✗', '✓'],
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Feature Comparison',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Colors.white)),
            const SizedBox(height: 12),
            // Header
            Row(children: [
              const Expanded(child: SizedBox()),
              _colHeader('Free'),
              _colHeader('Premium'),
            ]),
            const Divider(color: Colors.white24, height: 16),
            ...rows.map((r) => _comparisonRow(r[0], r[1], r[2])),
          ],
        ),
      ),
    );
  }

  Widget _colHeader(String label) {
    return SizedBox(
      width: 80,
      child: Text(label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700, color: Colors.white, fontSize: 13)),
    );
  }

  Widget _comparisonRow(String feature, String free, String premium) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(feature,
                style: GoogleFonts.lato(color: Colors.white70, fontSize: 13)),
          ),
          _colValue(free, false),
          _colValue(premium, true),
        ],
      ),
    );
  }

  Widget _colValue(String val, bool isPremium) {
    final isCheck = val == '✓';
    final isCross = val == '✗';
    return SizedBox(
      width: 80,
      child: Center(
        child: Text(
          val,
          style: TextStyle(
            color: isCross
                ? Colors.red[300]
                : isCheck
                    ? Colors.greenAccent
                    : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<void> _subscribe(SubscriptionProvider sub, String userId) async {
    if (userId.isEmpty) {
      _showSnack('Please sign in to subscribe.');
      return;
    }

    final plan = _plans.firstWhere((p) => p.planId == _selected.id);

    // Store pending details for Razorpay callbacks
    _pendingUserId = userId;
    _pendingPlanType = _selected;

    setState(() => _processing = true);

    final options = <String, dynamic>{
      'key': _rzpKey,
      // Razorpay amount is in paise (1 INR = 100 paise)
      'amount': (plan.price * 100).toInt(),
      'name': 'AgriSmart AI',
      'description': plan.name,
      'currency': 'INR',
      'prefill': {
        'contact': '',
        'email': '',
      },
      'theme': {'color': '#2E7D32'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      setState(() => _processing = false);
      _showSnack('Unable to open payment gateway: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final userId = _pendingUserId ?? '';
    final planType = _pendingPlanType ?? PlanType.monthly;
    final txId = response.paymentId ?? 'TXN_${DateTime.now().millisecondsSinceEpoch}';

    if (!mounted) return;
    final sub = context.read<SubscriptionProvider>();
    final ok = await sub.activatePremium(
      userId: userId,
      planType: planType,
      transactionId: txId,
      paymentMethod: 'razorpay',
    );

    if (mounted) {
      setState(() => _processing = false);
      if (ok) {
        _showSnack('🎉 Premium activated! Enjoy unlimited scans.');
        Navigator.pop(context);
      } else {
        _showSnack(sub.error ?? 'Activation failed. Contact support with TX: $txId');
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (mounted) {
      setState(() => _processing = false);
      final msg = response.message ?? 'Payment cancelled or failed.';
      _showSnack('Payment failed: $msg');
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (mounted) {
      setState(() => _processing = false);
      _showSnack('External wallet selected: ${response.walletName}');
    }
  }

  Future<void> _cancelPlan(SubscriptionProvider sub, String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Subscription'),
        content: const Text(
            'Are you sure you want to cancel your premium subscription?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep Premium')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Cancel', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await sub.cancelSubscription(userId);
      if (mounted) {
        _showSnack('Subscription cancelled. You are now on the Free plan.');
      }
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _OwnedBadge extends StatelessWidget {
  final SubscriptionPlan plan;
  final VoidCallback onCancel;
  const _OwnedBadge({required this.plan, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_rounded,
                  color: Colors.amber, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Active: ${plan.name}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontSize: 16)),
                    Text('You have access to all premium features.',
                        style: GoogleFonts.lato(
                            color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: onCancel,
          child: const Text('Cancel Subscription',
              style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    );
  }
}
