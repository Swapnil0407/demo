/// Smart Scan Screen - AI-powered Crop/Soil Detection with Requirements
library;

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/subscription_provider.dart';
import '../services/smart_scan_service.dart';
import '../utils/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/quota_bottom_sheet.dart';

class SmartScanScreen extends StatefulWidget {
  const SmartScanScreen({super.key});

  @override
  State<SmartScanScreen> createState() => _SmartScanScreenState();
}

class _SmartScanScreenState extends State<SmartScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final SmartScanService _scanService = SmartScanService();

  Uint8List? _imageBytes;
  ScanResult? _result;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _currentLocation;
  String _analysisStage = '';
  double _analysisProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _currentLocation = 'Location service disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _currentLocation = 'Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _currentLocation = 'Location permission permanently denied');
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentLocation = '📍 ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      });
    } catch (e) {
      setState(() => _currentLocation = 'Location error');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    // ── Quota gate ─────────────────────────────────────────────
    final sub = Provider.of<SubscriptionProvider>(context, listen: false);
    if (!sub.canScan) {
      _showQuotaExceededSheet(sub);
      return;
    }
    // ───────────────────────────────────────────────────────────
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _result = null;
          _errorMessage = null;
        });
        await _processImage(bytes);
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    }
  }

  Future<void> _processImage(Uint8List bytes) async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _analysisStage = 'Starting analysis...';
      _analysisProgress = 0.0;
    });

    try {
      // Simulate upload (in production, upload to Firebase Storage)
      final dummyUrl = 'scan_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Log start
      debugPrint('SmartScan: Starting image analysis...');

      final result = await _scanService.scanImage(
        bytes,
        dummyUrl,
        location: _currentLocation,
        progressCallback: (stage, progress) {
          debugPrint('SmartScan: Progress $progress - $stage');
          if (mounted) {
            setState(() {
              _analysisStage = stage;
              _analysisProgress = progress;
            });
          }
        },
      );

      debugPrint('SmartScan: Analysis complete! Result: ${result.name}');

      if (mounted) {
        // Record scan against daily quota
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final sub = Provider.of<SubscriptionProvider>(context, listen: false);
        sub.recordScan(auth.uid ?? '');

        setState(() {
          _result = result;
          _isProcessing = false;
          _analysisStage = '';
          _analysisProgress = 0.0;
        });
      }
    } catch (e) {
      debugPrint('SmartScan: ERROR - $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Detection failed: $e';
          _isProcessing = false;
          _analysisStage = '';
          _analysisProgress = 0.0;
        });
      }
    }
  }

  void _showQuotaExceededSheet(SubscriptionProvider sub) {
    showQuotaExceededSheet(
      context,
      scansUsed: sub.scansUsedToday,
      scanLimit: sub.scanLimit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context).languageCode;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(_getTitle(lang)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Instructions card
                  if (_result == null && !_isProcessing)
                    _buildInstructionsCard(lang).animate().fadeIn(),

                  const SizedBox(height: 16),

                  // Image preview
                  _buildImageSection().animate().fadeIn(duration: 500.ms),

                  const SizedBox(height: 20),

                  // Action buttons
                  if (!_isProcessing && _result == null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: _getCameraText(lang),
                            icon: Icons.camera_alt_rounded,
                            onPressed: () => _pickImage(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: _getGalleryText(lang),
                            icon: Icons.photo_library_rounded,
                            isOutlined: true,
                            onPressed: () => _pickImage(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),
                  ],

                  // Processing state
                  if (_isProcessing) ...[
                    const SizedBox(height: 20),
                    _buildProcessingState(lang).animate().fadeIn(),
                  ],

                  // Error
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    _buildErrorCard(_errorMessage!),
                  ],

                  // Results
                  if (_result != null) ...[
                    // Offline warning banner with retry
                    if (_result!.isOffline) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Colors.orange.shade50,
                            Colors.red.shade50,
                          ]),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.wifi_off_rounded,
                                    color: Colors.orange.shade700, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Offline Result — AI was unreachable',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _result!.offlineReason ??
                                  'Connect to internet and tap "Retry with AI" for accurate identification with diseases, fertilizers and recommendations.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade900,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (_imageBytes != null) {
                                    _processImage(_imageBytes!);
                                  }
                                },
                                icon: const Icon(Icons.auto_awesome,
                                    color: Colors.white, size: 18),
                                label: const Text('Retry with AI',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryGreen,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().shakeX(
                          hz: 2, amount: 2, duration: 400.ms),
                    ],

                    const SizedBox(height: 24),
                    _buildResultCard(_result!, lang).animate().fadeIn(),

                    const SizedBox(height: 16),

                    // Action buttons row
                    Row(
                      children: [
                        if (_result!.isOffline) ...[
                          Expanded(
                            child: CustomButton(
                              text: 'Retry AI',
                              icon: Icons.refresh_rounded,
                              onPressed: () {
                                if (_imageBytes != null) {
                                  _processImage(_imageBytes!);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: CustomButton(
                            text: _getScanAgainText(lang),
                            icon: Icons.camera_alt_rounded,
                            isOutlined: true,
                            onPressed: () {
                              setState(() {
                                _imageBytes = null;
                                _result = null;
                                _errorMessage = null;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard(String lang) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen.withValues(alpha: 0.1),
            AppTheme.primaryGreen.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: AppTheme.primaryGreen,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            _getInstructionTitle(lang),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _getInstructionText(lang),
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: _imageBytes != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                _imageBytes!,
                fit: BoxFit.cover,
              ),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_search_rounded,
                  size: 80,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No image selected',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildProcessingState(String lang) {
    return Column(
      children: [
        // Circular progress with percentage
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 90,
              height: 90,
              child: CircularProgressIndicator(
                value: _analysisProgress,
                strokeWidth: 6,
                color: AppTheme.primaryGreen,
                backgroundColor: Colors.grey.shade200,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(_analysisProgress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                if (_analysisProgress > 0 && _analysisProgress < 1)
                  Text(
                    'Analyzing',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Analysis stage
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
          ),
          child: Text(
            _analysisStage.isEmpty ? _getProcessingText(lang) : _analysisStage,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryGreen,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        // Linear progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _analysisProgress,
            minHeight: 6,
            color: AppTheme.primaryGreen,
            backgroundColor: Colors.grey.shade200,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _getProcessingSubtext(lang),
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(ScanResult result, String lang) {
    final isCrop = result.type == ScanType.crop;
    final color = isCrop ? Colors.green : Colors.brown;
    final icon = isCrop ? Icons.eco_rounded : Icons.terrain_rounded;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.15),
                  color.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCrop ? _getCropText(lang) : _getSoilText(lang),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            result.name,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          if (result.marathiName.isNotEmpty)
                            Text(
                              result.marathiName,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // AI source badge
                Align(
                  alignment: Alignment.centerLeft,
                  child: _sourceBadge(result.source),
                ),
                const SizedBox(height: 16),
                // Confidence
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: color, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${_getConfidenceText(lang)}: ${(result.confidence * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                // Location
                if (result.location != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on_rounded, color: Colors.blue.shade700, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          result.location!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Content Sections
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Diseases (for crops only)
                if (isCrop && result.diseases.isNotEmpty) ...[
                  _buildSectionHeader('⚠️ Diseases', Colors.red.shade700),
                  const SizedBox(height: 12),
                  ...result.diseases.map((disease) => _buildBulletPoint(disease, Colors.red)),
                  const SizedBox(height: 20),
                ],
                
                // Fertilizers
                if (result.fertilizers.isNotEmpty) ...[
                  _buildSectionHeader('🌱 Fertilizers Required', Colors.green.shade700),
                  const SizedBox(height: 12),
                  ...result.fertilizers.map((fertilizer) => _buildTreatmentCard(fertilizer, Colors.green)),
                  const SizedBox(height: 20),
                ],
                
                // Pesticides (for crops only)
                if (isCrop && result.pesticides.isNotEmpty) ...[
                  _buildSectionHeader('🛡️ Pesticides Required', Colors.orange.shade700),
                  const SizedBox(height: 12),
                  ...result.pesticides.map((pesticide) => _buildTreatmentCard(pesticide, Colors.orange)),
                  const SizedBox(height: 20),
                ],
                
                // Watering Schedule
                if (result.wateringSchedule.isNotEmpty) ...[
                  _buildSectionHeader('💧 Watering Schedule', Colors.blue.shade700),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      result.wateringSchedule,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.8,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Basic Requirements
                Text(
                  _getRequirementsText(lang),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...result.requirements.entries.map((entry) {
                  return _buildRequirementRow(
                    entry.key,
                    entry.value.toString(),
                    color,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementRow(String label, String value, Color color) {
    if (value.isEmpty || value == 'Not specified') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }

  Widget _buildBulletPoint(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 8, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentCard(dynamic treatment, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              treatment.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.image_not_supported,
                    color: color,
                    size: 30,
                  ),
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: color,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // Text
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                treatment.name,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Translations
  String _getTitle(String lang) {
    switch (lang) {
      case 'hi': return 'स्मार्ट स्कैन';
      case 'mr': return 'स्मार्ट स्कॅन';
      default: return 'Smart Scan';
    }
  }

  String _getCameraText(String lang) {
    switch (lang) {
      case 'hi': return 'कैमरा';
      case 'mr': return 'कॅमेरा';
      default: return 'Camera';
    }
  }

  String _getGalleryText(String lang) {
    switch (lang) {
      case 'hi': return 'गैलरी';
      case 'mr': return 'गॅलरी';
      default: return 'Gallery';
    }
  }

  String _getInstructionTitle(String lang) {
    switch (lang) {
      case 'hi': return 'फसल या मिट्टी की पहचान करें';
      case 'mr': return 'पीक किंवा माती ओळखा';
      default: return 'Identify Crop or Soil';
    }
  }

  String _getInstructionText(String lang) {
    switch (lang) {
      case 'hi': return 'फसल या मिट्टी की फोटो लें। हमारी AI तकनीक पहचान करेगी और आवश्यक जानकारी देगी।';
      case 'mr': return 'पीक किंवा मातीचा फोटो घ्या. आमचं AI ओळखेल आणि आवश्यक माहिती देईल.';
      default: return 'Take a photo of crop or soil. Our AI will identify it and provide required information.';
    }
  }

  String _getProcessingText(String lang) {
    switch (lang) {
      case 'hi': return 'विश्लेषण हो रहा है...';
      case 'mr': return 'विश्लेषण करत आहे...';
      default: return 'Analyzing...';
    }
  }

  String _getProcessingSubtext(String lang) {
    switch (lang) {
      case 'hi': return 'AI छवि का विश्लेषण कर रहा है और\nआवश्यक जानकारी प्राप्त कर रहा है';
      case 'mr': return 'AI प्रतिमेचे विश्लेषण करत आहे आणि\nआवश्यक माहिती मिळवत आहे';
      default: return 'AI is analyzing the image and\nfetching requirements';
    }
  }

  String _getCropText(String lang) {
    switch (lang) {
      case 'hi': return 'फसल पहचानी गई';
      case 'mr': return 'पीक ओळखलं';
      default: return 'Crop Detected';
    }
  }

  String _getSoilText(String lang) {
    switch (lang) {
      case 'hi': return 'मिट्टी पहचानी गई';
      case 'mr': return 'माती ओळखली';
      default: return 'Soil Detected';
    }
  }

  String _getConfidenceText(String lang) {
    switch (lang) {
      case 'hi': return 'विश्वास';
      case 'mr': return 'विश्वास';
      default: return 'Confidence';
    }
  }

  String _getRequirementsText(String lang) {
    switch (lang) {
      case 'hi': return 'आवश्यक जानकारी';
      case 'mr': return 'आवश्यक माहिती';
      default: return 'Requirements & Information';
    }
  }

  String _getScanAgainText(String lang) {
    switch (lang) {
      case 'hi': return 'फिर से स्कैन करें';
      case 'mr': return 'पुन्हा स्कॅन करा';
      default: return 'Scan Again';
    }
  }

  // ── AI source badge ─────────────────────────────────────────────
  Widget _sourceBadge(String source) {
    final IconData icon;
    final String label;
    final Color color;
    switch (source) {
      case 'offline_tflite':
        icon  = Icons.memory_rounded;
        label = 'Offline AI';
        color = Colors.blue.shade700;
        break;
      case 'offline_color':
        icon  = Icons.offline_bolt_rounded;
        label = 'Color Detection';
        color = Colors.orange.shade700;
        break;
      case 'error':
        icon  = Icons.error_outline_rounded;
        label = 'Error';
        color = Colors.red.shade700;
        break;
      case 'gemini':
      default:
        icon  = Icons.cloud_done_rounded;
        label = 'Online AI';
        color = Colors.green.shade700;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
