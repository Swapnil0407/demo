/// Admin Analytics Screen — Revenue, scan trends, disease frequency charts.
/// Uses fl_chart for all visualizations.
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/firestore_service.dart';
import '../../services/subscription_service.dart';
import '../../utils/app_theme.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _loading = true;

  // Summary stats
  int _totalUsers = 0;
  int _totalScans = 0;
  int _newUsers7d = 0;
  int _scans7d = 0;
  int _premiumCount = 0;
  double _totalRevenue = 0;

  // Chart data
  Map<String, int> _topDiseases = {};
  Map<String, double> _monthlyRevenue = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final fs = FirestoreService();
      final ss = SubscriptionService();

      final results = await Future.wait([
        fs.getUserCount(),
        fs.getTotalScanCount(),
        fs.getNewUsersInLastDays(7),
        fs.getScansInLastDays(7),
        ss.getPremiumSubscriberCount(),
        ss.getTotalRevenue(),
        fs.getTopDiseases(limit: 8),
        ss.getMonthlyRevenue(),
      ]);

      if (!mounted) return;
      setState(() {
        _totalUsers = results[0] as int;
        _totalScans = results[1] as int;
        _newUsers7d = results[2] as int;
        _scans7d = results[3] as int;
        _premiumCount = results[4] as int;
        _totalRevenue = results[5] as double;
        _topDiseases = results[6] as Map<String, int>;
        _monthlyRevenue = results[7] as Map<String, double>;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      appBar: AppBar(
        title: Text('Analytics',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        flexibleSpace: Container(
            decoration: const BoxDecoration(gradient: AppTheme.darkGradient)),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadAll,
              tooltip: 'Refresh'),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Revenue'),
            Tab(text: 'Diseases'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                _buildOverviewTab(),
                _buildRevenueTab(),
                _buildDiseasesTab(),
              ],
            ),
    );
  }

  // ─── Overview Tab ───────────────────────────────────────────

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionLabel('Summary'),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _statCard('Total Users', _totalUsers.toString(),
                  Icons.people_rounded, AppTheme.primaryGreen),
              _statCard('Total Scans', _totalScans.toString(),
                  Icons.document_scanner_rounded, Colors.blue),
              _statCard('Premium Users', _premiumCount.toString(),
                  Icons.star_rounded, Colors.amber),
              _statCard('Revenue', '₹${_totalRevenue.toStringAsFixed(0)}',
                  Icons.currency_rupee_rounded, Colors.purple),
            ],
          ),
          const SizedBox(height: 20),
          _sectionLabel('Last 7 Days'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _statCard('New Users', _newUsers7d.toString(),
                    Icons.person_add_rounded, Colors.teal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard('New Scans', _scans7d.toString(),
                    Icons.qr_code_scanner_rounded, Colors.orange),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionLabel('Subscription Split'),
          const SizedBox(height: 8),
          _buildSubscriptionPieChart(),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPieChart() {
    final freeCount = (_totalUsers - _premiumCount).clamp(0, _totalUsers);
    final total = _totalUsers > 0 ? _totalUsers.toDouble() : 1;
    return _card(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 50,
                sections: [
                  PieChartSectionData(
                    value: _premiumCount.toDouble(),
                    title:
                        '${(_premiumCount / total * 100).toStringAsFixed(1)}%',
                    color: Colors.amber,
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                  PieChartSectionData(
                    value: freeCount.toDouble(),
                    title: '${(freeCount / total * 100).toStringAsFixed(1)}%',
                    color: AppTheme.accentGreen,
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ],
                pieTouchData: PieTouchData(enabled: false),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(Colors.amber, 'Premium ($_premiumCount)'),
              const SizedBox(width: 20),
              _legend(AppTheme.accentGreen, 'Free ($freeCount)'),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Revenue Tab ────────────────────────────────────────────

  Widget _buildRevenueTab() {
    final entries = _monthlyRevenue.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    if (entries.isEmpty) {
      return const Center(
          child: Text('No revenue data yet.',
              style: TextStyle(color: Colors.grey)));
    }

    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionLabel('Monthly Revenue (₹)'),
        const SizedBox(height: 8),
        _card(
          child: SizedBox(
            height: 260,
            child: Padding(
              padding: const EdgeInsets.only(top: 8, right: 16),
              child: BarChart(
                BarChartData(
                  maxY: maxY * 1.2,
                  barGroups: entries.asMap().entries.map((e) {
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value.value,
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryGreen, AppTheme.accentGreen],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6)),
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= entries.length) {
                            return const SizedBox.shrink();
                          }
                          final parts = entries[idx].key.split('-');
                          final label = parts.length == 2
                              ? _monthName(int.tryParse(parts[1]) ?? 1)
                              : entries[idx].key;
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(label,
                                style: const TextStyle(fontSize: 10)),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) => Text(
                          '₹${_compactNum(v.toInt())}',
                          style: const TextStyle(fontSize: 10),
                        ),
                        reservedSize: 44,
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.withValues(alpha: 0.15),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _sectionLabel('Total Revenue Breakdown'),
        const SizedBox(height: 8),
        ...entries.map(
          (e) => ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppTheme.primaryGreen,
              child: Icon(Icons.calendar_month, color: Colors.white, size: 18),
            ),
            title: Text(e.key),
            trailing: Text('₹${e.value.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                    fontSize: 16)),
          ),
        ),
      ],
    );
  }

  // ─── Diseases Tab ────────────────────────────────────────────

  Widget _buildDiseasesTab() {
    if (_topDiseases.isEmpty) {
      return const Center(
          child: Text('No scan data yet.', style: TextStyle(color: Colors.grey)));
    }

    final entries = _topDiseases.entries.toList();
    final total = entries.fold<int>(0, (s, e) => s + e.value);
    final colors = [
      Colors.red,
      Colors.orange,
      Colors.amber,
      Colors.green,
      Colors.teal,
      Colors.blue,
      Colors.purple,
      Colors.pink,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionLabel('Top Detected Diseases'),
        const SizedBox(height: 8),
        _card(
          child: SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                maxY: (entries.first.value * 1.3).toDouble(),
                barGroups: entries.asMap().entries.map((e) {
                  final color = colors[e.key % colors.length];
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value.toDouble(),
                        color: color,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
                titlesData: const FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                  ),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.withValues(alpha: 0.15), strokeWidth: 1),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...entries.asMap().entries.map((e) {
          final color = colors[e.key % colors.length];
          final pct = total > 0 ? (e.value.value / total * 100) : 0.0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: color, radius: 6),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    e.value.key,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text('${e.value.value} scans',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${pct.toStringAsFixed(1)}%',
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ─── Shared helpers ──────────────────────────────────────────

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return _card(
      child: Row(
        children: [
          CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text,
        style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppTheme.primaryGreen));
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        CircleAvatar(backgroundColor: color, radius: 6),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  String _monthName(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']
          [(m - 1).clamp(0, 11)];

  String _compactNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}
