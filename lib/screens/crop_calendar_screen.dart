/// Crop Calendar Screen — AI-powered personalized crop schedule
/// Users add their own crops → Gemini generates step-by-step guide
/// for the entire season with all stages from preparation to harvest.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/crop_calendar_model.dart';
import '../providers/auth_provider.dart';
import '../services/crop_calendar_service.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';

// ══════════════════════════════════════════════════════════════════════
//  MAIN SCREEN — shows user's crop calendars list
// ══════════════════════════════════════════════════════════════════════

class CropCalendarScreen extends StatefulWidget {
  const CropCalendarScreen({super.key});

  @override
  State<CropCalendarScreen> createState() => _CropCalendarScreenState();
}

class _CropCalendarScreenState extends State<CropCalendarScreen> {
  final CropCalendarService _service = CropCalendarService();
  List<CropCalendar> _calendars = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCalendars();
  }

  Future<void> _loadCalendars() async {
    setState(() => _isLoading = true);
    final uid = context.read<AuthProvider>().uid;
    if (uid != null) {
      _calendars = await _service.getUserCalendars(uid);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ──
          SliverAppBar(
            expandedHeight: 130,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('My Crop Calendar',
                  style: TextStyle(fontSize: 18)),
              background: Container(
                decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient),
                child: const Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 16, bottom: 44),
                    child: Text('माझे पीक दिनदर्शिका',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
                ),
              ),
            ),
          ),

          // ── Info Banner ──
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade50,
                    Colors.blue.shade50,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.green.shade700),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Add your crop → AI generates a personalized step-by-step guide for the entire season!',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.1),
          ),

          // ── Content ──
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_calendars.isEmpty)
            SliverFillRemaining(child: _buildEmptyState())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cal = _calendars[index];
                  return AnimatedCard(
                    index: index,
                    onTap: () => _openCalendarDetail(cal),
                    child: _CalendarCard(
                      calendar: cal,
                      isDark: isDark,
                      onDelete: () => _deleteCalendar(cal),
                    ),
                  );
                },
                childCount: _calendars.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),

      // ── FAB: Add New Crop ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewCrop,
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Crop',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month_outlined,
              size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No crop schedules yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text('Tap "Add Crop" to create your\npersonalized growing calendar',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addNewCrop,
            icon: const Icon(Icons.add),
            label: const Text('Add Your First Crop'),
          ),
        ],
      ).animate().fadeIn(duration: 500.ms),
    );
  }

  Future<void> _addNewCrop() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddCropScheduleScreen()),
    );
    if (result == true) _loadCalendars();
  }

  void _openCalendarDetail(CropCalendar cal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => CalendarDetailScreen(calendarId: cal.id)),
    );
    _loadCalendars(); // Refresh after returning
  }

  Future<void> _deleteCalendar(CropCalendar cal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Schedule?'),
        content: Text('Remove "${cal.cropName}" calendar? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await _service.deleteCalendar(cal.id);
      _loadCalendars();
    }
  }
}

// ══════════════════════════════════════════════════════════════════════
//  CALENDAR CARD — shows crop summary + progress
// ══════════════════════════════════════════════════════════════════════

class _CalendarCard extends StatelessWidget {
  final CropCalendar calendar;
  final bool isDark;
  final VoidCallback onDelete;

  const _CalendarCard({
    required this.calendar,
    required this.isDark,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final progress = calendar.progress;
    final progressPct = (progress * 100).toInt();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), blurRadius: 12)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppTheme.cardGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                    child:
                        Text('🌾', style: TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(calendar.cropName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    if (calendar.marathiName.isNotEmpty)
                      Text(calendar.marathiName,
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
              ),
              _statusBadge(calendar.status),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: Colors.grey.shade500),
                onSelected: (v) {
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      )),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Info row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _infoChip(Icons.calendar_today, 'Sown: ${calendar.sowingDate}'),
              _infoChip(Icons.wb_sunny_outlined, calendar.season),
              _infoChip(Icons.water_drop_outlined, calendar.irrigationType),
            ],
          ),
          const SizedBox(height: 12),

          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      progress >= 1.0 ? Colors.green : AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$progressPct%',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),

          // Current stage + steps
          Row(
            children: [
              Icon(Icons.flag_outlined, size: 14, color: Colors.orange.shade700),
              const SizedBox(width: 4),
              Text('Current: ${calendar.currentStage}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12, color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              Text('${calendar.completedSteps}/${calendar.steps.length} steps',
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final colors = {
      'active': Colors.green,
      'completed': Colors.blue,
      'archived': Colors.grey,
    };
    final color = colors[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey.shade600),
          const SizedBox(width: 3),
          Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style:
                    TextStyle(fontSize: 10, color: Colors.grey.shade700)),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  ADD CROP SCHEDULE SCREEN — user inputs crop details → AI generates
// ══════════════════════════════════════════════════════════════════════

class AddCropScheduleScreen extends StatefulWidget {
  const AddCropScheduleScreen({super.key});

  @override
  State<AddCropScheduleScreen> createState() => _AddCropScheduleScreenState();
}

class _AddCropScheduleScreenState extends State<AddCropScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropController = TextEditingController();
  final _regionController = TextEditingController();
  final _areaController = TextEditingController(text: '1');

  String _season = 'Kharif';
  String _soilType = '';
  String _irrigationType = 'Rainfed';
  String _landUnit = 'acres';
  DateTime _sowingDate = DateTime.now();
  bool _isGenerating = false;
  String _generatingStatus = '';
  double _generatingProgress = 0;

  final _seasons = ['Kharif', 'Rabi', 'Zaid / Summer', 'Year-round'];
  final _soilTypes = [
    '', 'Black Soil', 'Alluvial Soil', 'Red Soil', 'Laterite Soil',
    'Sandy Soil', 'Clay Soil', 'Loamy Soil',
  ];
  final _irrigationTypes = [
    'Rainfed', 'Drip', 'Sprinkler', 'Flood / Furrow', 'Micro-sprinkler',
  ];
  final _landUnits = ['acres', 'hectares', 'guntha', 'bigha'];

  @override
  void dispose() {
    _cropController.dispose();
    _regionController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sowingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _sowingDate = picked);
  }

  Future<void> _generateAndSave() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = context.read<AuthProvider>().uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')));
      return;
    }

    setState(() {
      _isGenerating = true;
      _generatingStatus = '🤖 Connecting to Gemini AI...';
      _generatingProgress = 0.1;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _generatingStatus = '🌱 Analyzing crop requirements...';
        _generatingProgress = 0.3;
      });

      final service = CropCalendarService();
      final sowDateStr = DateFormat('dd MMM yyyy').format(_sowingDate);

      await Future.delayed(const Duration(milliseconds: 400));
      setState(() {
        _generatingStatus = '📊 Generating step-by-step schedule...';
        _generatingProgress = 0.5;
      });

      final result = await service.generateSchedule(
        cropName: _cropController.text.trim(),
        sowingDate: sowDateStr,
        season: _season,
        soilType: _soilType,
        region: _regionController.text.trim(),
        irrigationType: _irrigationType,
        landArea: double.tryParse(_areaController.text) ?? 1.0,
        landUnit: _landUnit,
      );

      setState(() {
        _generatingStatus = '💾 Saving your calendar...';
        _generatingProgress = 0.85;
      });

      final steps = result['steps'] as List<CalendarStep>;
      final marathiName = result['marathiName'] as String? ?? '';
      final summary = result['summary'] as String? ?? '';

      final calendar = CropCalendar(
        id: '',
        userId: uid,
        cropName: _cropController.text.trim(),
        marathiName: marathiName,
        sowingDate: DateFormat('yyyy-MM-dd').format(_sowingDate),
        season: _season,
        soilType: _soilType,
        region: _regionController.text.trim(),
        irrigationType: _irrigationType,
        landArea: double.tryParse(_areaController.text) ?? 1.0,
        landUnit: _landUnit,
        steps: steps,
        aiSummary: summary,
      );

      await service.saveCalendar(calendar);

      setState(() {
        _generatingStatus = '✅ Calendar ready!';
        _generatingProgress = 1.0;
      });

      await Future.delayed(const Duration(milliseconds: 600));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '✅ Created ${steps.length}-step calendar for "${_cropController.text.trim()}"'),
          backgroundColor: Colors.green,
        ));
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _generatingStatus = '';
        _generatingProgress = 0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('❌ Failed: $e'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Crop Schedule'),
        flexibleSpace: Container(
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
      ),
      body: _isGenerating ? _buildGeneratingView() : _buildForm(),
    );
  }

  Widget _buildGeneratingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(strokeWidth: 3),
            const SizedBox(height: 24),
            Text(_generatingStatus,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _generatingProgress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor:
                    const AlwaysStoppedAnimation(AppTheme.primaryGreen),
              ),
            ),
            const SizedBox(height: 12),
            Text('Gemini AI is creating a personalized\ngrowing guide for your crop...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ],
        ).animate().fadeIn(),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Crop Name ──
            _sectionLabel('🌱 Crop Name / पिकाचे नाव *'),
            TextFormField(
              controller: _cropController,
              decoration: InputDecoration(
                hintText: 'e.g. Soybean, Wheat, Sugarcane, Onion...',
                prefixIcon: const Icon(Icons.eco),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter crop name' : null,
            ),
            const SizedBox(height: 16),

            // ── Sowing Date ──
            _sectionLabel('📅 Sowing / Planting Date *'),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppTheme.primaryGreen),
                    const SizedBox(width: 12),
                    Text(DateFormat('dd MMMM yyyy').format(_sowingDate),
                        style: const TextStyle(fontSize: 15)),
                    const Spacer(),
                    Icon(Icons.edit, size: 18, color: Colors.grey.shade500),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Season ──
            _sectionLabel('☀️ Season / हंगाम'),
            DropdownButtonFormField<String>(
              initialValue: _season,
              decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.wb_sunny)),
              items: _seasons
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _season = v ?? 'Kharif'),
            ),
            const SizedBox(height: 16),

            // ── Soil Type ──
            _sectionLabel('🌍 Soil Type / माती प्रकार'),
            DropdownButtonFormField<String>(
              initialValue: _soilType,
              decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.landscape)),
              items: _soilTypes
                  .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.isEmpty ? 'Not specified' : s)))
                  .toList(),
              onChanged: (v) => setState(() => _soilType = v ?? ''),
            ),
            const SizedBox(height: 16),

            // ── Region ──
            _sectionLabel('📍 Region / प्रदेश'),
            TextFormField(
              controller: _regionController,
              decoration: InputDecoration(
                hintText: 'e.g. Vidarbha, Marathwada, Western Maharashtra...',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // ── Irrigation ──
            _sectionLabel('💧 Irrigation Type / सिंचन'),
            DropdownButtonFormField<String>(
              initialValue: _irrigationType,
              decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.water_drop)),
              items: _irrigationTypes
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _irrigationType = v ?? 'Rainfed'),
            ),
            const SizedBox(height: 16),

            // ── Land Area ──
            _sectionLabel('📐 Land Area / जमीन क्षेत्र'),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _areaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '1.0',
                      prefixIcon: const Icon(Icons.square_foot),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _landUnit,
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12))),
                    items: _landUnits
                        .map(
                            (u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _landUnit = v ?? 'acres'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── Generate Button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _generateAndSave,
                icon: const Icon(Icons.auto_awesome, color: Colors.white),
                label: const Text('Generate AI Schedule',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text('Powered by Gemini AI 🤖',
                  style:
                      TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  CALENDAR DETAIL SCREEN — step-by-step guide view
// ══════════════════════════════════════════════════════════════════════

class CalendarDetailScreen extends StatefulWidget {
  final String calendarId;
  const CalendarDetailScreen({super.key, required this.calendarId});

  @override
  State<CalendarDetailScreen> createState() => _CalendarDetailScreenState();
}

class _CalendarDetailScreenState extends State<CalendarDetailScreen> {
  final CropCalendarService _service = CropCalendarService();
  CropCalendar? _calendar;
  bool _isLoading = true;

  // Group steps by stage for section headers
  final _stageIcons = <String, IconData>{
    'Land Preparation': Icons.construction,
    'Seed Treatment': Icons.science,
    'Sowing': Icons.grass,
    'Germination': Icons.spa,
    'Vegetative Growth': Icons.nature,
    'Tillering': Icons.park,
    'Flowering': Icons.local_florist,
    'Fruiting': Icons.apple,
    'Grain Filling': Icons.grain,
    'Maturity': Icons.check_circle_outline,
    'Harvesting': Icons.agriculture,
    'Post-Harvest': Icons.inventory_2,
    'Storage': Icons.warehouse,
  };

  final _stageColors = <String, Color>{
    'Land Preparation': Colors.brown,
    'Seed Treatment': Colors.purple,
    'Sowing': Colors.green,
    'Germination': Colors.lightGreen,
    'Vegetative Growth': Colors.teal,
    'Tillering': Colors.cyan,
    'Flowering': Colors.pink,
    'Fruiting': Colors.orange,
    'Grain Filling': Colors.amber,
    'Maturity': Colors.deepOrange,
    'Harvesting': Colors.red,
    'Post-Harvest': Colors.indigo,
    'Storage': Colors.blueGrey,
  };

  @override
  void initState() {
    super.initState();
    _loadCalendar();
  }

  Future<void> _loadCalendar() async {
    setState(() => _isLoading = true);
    _calendar = await _service.getCalendar(widget.calendarId);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _toggleStep(int index, bool value) async {
    await _service.updateStepStatus(widget.calendarId, index, value);
    _loadCalendar();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final cal = _calendar;
    if (cal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Calendar not found')),
      );
    }

    final progress = cal.progress;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group steps by stage
    final stageGroups = <String, List<MapEntry<int, CalendarStep>>>{};
    for (var i = 0; i < cal.steps.length; i++) {
      final stage = cal.steps[i].stage;
      stageGroups.putIfAbsent(stage, () => []);
      stageGroups[stage]!.add(MapEntry(i, cal.steps[i]));
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(cal.cropName, style: const TextStyle(fontSize: 18)),
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppTheme.primaryGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 60, 16, 60),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (cal.marathiName.isNotEmpty)
                          Text(cal.marathiName,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _headerChip(Icons.calendar_today, cal.sowingDate),
                            const SizedBox(width: 8),
                            _headerChip(Icons.wb_sunny, cal.season),
                            const SizedBox(width: 8),
                            _headerChip(Icons.water_drop, cal.irrigationType),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Progress
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.3),
                                  valueColor: const AlwaysStoppedAnimation(
                                      Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${(progress * 100).toInt()}% • ${cal.completedSteps}/${cal.steps.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── AI Summary ──
          if (cal.aiSummary.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.blue.shade50,
                    Colors.green.shade50,
                  ]),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🤖', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(cal.aiSummary,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue.shade900,
                              height: 1.4)),
                    ),
                  ],
                ),
              ).animate().fadeIn(),
            ),

          // ── Steps by Stage ──
          ...stageGroups.entries.expand((entry) {
            final stage = entry.key;
            final stepsInStage = entry.value;
            final icon = _stageIcons[stage] ?? Icons.circle;
            final color = _stageColors[stage] ?? Colors.grey;
            final allDone = stepsInStage.every((e) => e.value.isCompleted);

            return [
              // Stage header
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 10),
                      Text(stage,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      const Spacer(),
                      if (allDone)
                        Icon(Icons.check_circle,
                            color: Colors.green.shade600, size: 18),
                    ],
                  ),
                ),
              ),

              // Steps in this stage
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, idx) {
                    final stepEntry = stepsInStage[idx];
                    final stepIdx = stepEntry.key;
                    final step = stepEntry.value;
                    return _StepTile(
                      step: step,
                      stepNumber: stepIdx + 1,
                      color: color,
                      isDark: isDark,
                      sowingDate: _parseSowDate(cal.sowingDate),
                      onToggle: (v) => _toggleStep(stepIdx, v),
                    );
                  },
                  childCount: stepsInStage.length,
                ),
              ),
            ];
          }),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  DateTime _parseSowDate(String dateStr) {
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return DateTime.now();
    }
  }

  Widget _headerChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  STEP TILE — individual checklist item
// ══════════════════════════════════════════════════════════════════════

class _StepTile extends StatelessWidget {
  final CalendarStep step;
  final int stepNumber;
  final Color color;
  final bool isDark;
  final DateTime sowingDate;
  final ValueChanged<bool> onToggle;

  const _StepTile({
    required this.step,
    required this.stepNumber,
    required this.color,
    required this.isDark,
    required this.sowingDate,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final fromDate = sowingDate.add(Duration(days: step.dayFrom));
    final toDate = sowingDate.add(Duration(days: step.dayTo));
    final dateRange =
        '${DateFormat('dd MMM').format(fromDate)} – ${DateFormat('dd MMM').format(toDate)}';

    final dayLabel = step.dayFrom < 0
        ? '${step.dayFrom} to ${step.dayTo} days'
        : 'Day ${step.dayFrom}–${step.dayTo}';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(
        color: step.isCompleted
            ? Colors.green.withValues(alpha: 0.05)
            : (isDark ? AppTheme.cardDark : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: step.isCompleted
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showStepDetail(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox
              Checkbox(
                value: step.isCompleted,
                onChanged: (v) => onToggle(v ?? false),
                activeColor: Colors.green,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        decoration: step.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: step.isCompleted
                            ? Colors.grey.shade500
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule,
                            size: 12, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(dayLabel,
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade500)),
                        const SizedBox(width: 8),
                        Icon(Icons.date_range,
                            size: 12, color: color.withValues(alpha: 0.7)),
                        const SizedBox(width: 4),
                        Text(dateRange,
                            style: TextStyle(
                                fontSize: 11,
                                color: color,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(step.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.3)),
                  ],
                ),
              ),

              Icon(Icons.chevron_right,
                  size: 18, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  void _showStepDetail(BuildContext context) {
    final fromDate = sowingDate.add(Duration(days: step.dayFrom));
    final toDate = sowingDate.add(Duration(days: step.dayTo));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),

            // Stage badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(step.stage,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
            const SizedBox(height: 12),

            // Title
            Text('Step $stepNumber: ${step.title}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),

            // Date info
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Text(
                  step.dayFrom < 0
                      ? '${step.dayFrom} to ${step.dayTo} days from sowing'
                      : 'Day ${step.dayFrom} – ${step.dayTo}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.date_range, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  '${DateFormat('dd MMM yyyy').format(fromDate)} – ${DateFormat('dd MMM yyyy').format(toDate)}',
                  style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            Text('Instructions',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.grey.shade800)),
            const SizedBox(height: 6),
            Text(step.description,
                style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.grey.shade700)),
            const SizedBox(height: 20),

            // Toggle button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  onToggle(!step.isCompleted);
                  Navigator.pop(context);
                },
                icon: Icon(
                  step.isCompleted
                      ? Icons.undo
                      : Icons.check_circle,
                  color: Colors.white,
                ),
                label: Text(
                  step.isCompleted ? 'Mark as Pending' : 'Mark as Done',
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: step.isCompleted
                      ? Colors.orange
                      : Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
