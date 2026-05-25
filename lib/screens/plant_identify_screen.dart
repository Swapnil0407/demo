/// Plant Identification Screen — AI-powered plant species recognition
library;

import 'dart:developer' as developer;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/subscription_provider.dart';
import '../services/ml_service.dart';
import '../utils/app_theme.dart';
import '../utils/translations.dart';
import '../widgets/custom_button.dart';
import '../widgets/quota_bottom_sheet.dart';

class PlantIdentifyScreen extends StatefulWidget {
  const PlantIdentifyScreen({super.key});

  @override
  State<PlantIdentifyScreen> createState() => _PlantIdentifyScreenState();
}

class _PlantIdentifyScreenState extends State<PlantIdentifyScreen> {
  final ImagePicker _picker = ImagePicker();
  final MLService _mlService = MLService();

  Uint8List? _imageBytes;
  Map<String, dynamic>? _result;
  bool _isProcessing = false;
  String? _errorMessage;

  Future<void> _pickImage(ImageSource source) async {
    // ── Quota gate ─────────────────────────────────────────────
    final sub = Provider.of<SubscriptionProvider>(context, listen: false);
    if (!sub.canScan) {
      showQuotaExceededSheet(
        context,
        scansUsed: sub.scansUsedToday,
        scanLimit: sub.scanLimit,
      );
      return;
    }
    // ───────────────────────────────────────────────────────────
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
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
    });

    try {
      final result = await _mlService.identifyPlant(imageBytes: bytes);

      if (result['type'] == 'not_plant') {
        setState(() {
          _errorMessage = 'This doesn\'t appear to be a plant. Please take a photo of a plant.';
          _isProcessing = false;
        });
        return;
      }

      setState(() {
        _result = result;
        _isProcessing = false;
      });

      // Record scan against daily quota
      if (mounted) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final sub = Provider.of<SubscriptionProvider>(context, listen: false);
        sub.recordScan(auth.uid ?? '');
      }
    } catch (e) {
      developer.log('Plant ID error: $e', name: 'PlantIdentify');
      String msg = 'Plant identification failed.';
      final err = e.toString().toLowerCase();
      // More precise rate limit detection
      if (err.contains('429') || 
          err.contains('rate limit') || 
          err.contains('quota exceeded') ||
          err.contains('resource has been exhausted')) {
        msg = 'AI rate limit reached. Please wait a moment and try again.';
      } else if (err.contains('timed out') || err.contains('timeout')) {
        msg = 'Request timed out. Check your internet connection.';
      } else if (err.contains('api key') || err.contains('invalid_api_key')) {
        msg = 'AI service not configured. Contact support.';
      } else if (err.contains('network') || err.contains('connection')) {
        msg = 'Network error. Check your internet connection.';
      } else {
        // Show actual error for debugging
        msg = 'Error: ${e.toString().substring(0, e.toString().length > 100 ? 100 : e.toString().length)}';
      }
      setState(() {
        _errorMessage = msg;
        _isProcessing = false;
      });
    }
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
              title: Text(AppTranslations.translate(
                'Plant Identifier',
                'पौधा पहचान',
                'वनस्पती ओळख',
                lang,
              )),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Instructions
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
                            text: AppTranslations.translate('Camera', 'कैमरा', 'कॅमेरा', lang),
                            icon: Icons.camera_alt_rounded,
                            onPressed: () => _pickImage(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: AppTranslations.translate('Gallery', 'गैलरी', 'गॅलरी', lang),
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
                    Column(
                      children: [
                        const SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppTranslations.translate(
                            'Identifying plant...',
                            'पौधा पहचान रहा है...',
                            'वनस्पती ओळखत आहे...',
                            lang,
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppTranslations.translate(
                            'Analyzing leaves, stems, and features',
                            'पत्तियों, तनों और विशेषताओं का विश्लेषण',
                            'पाने, देठ आणि वैशिष्ट्ये तपासत आहे',
                            lang,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(),
                  ],

                  // Error
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.errorRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: AppTheme.errorRed),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: AppTheme.errorRed),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: AppTranslations.translate('Try Again', 'फिर कोशिश करें', 'पुन्हा प्रयत्न करा', lang),
                      icon: Icons.refresh_rounded,
                      isOutlined: true,
                      onPressed: () {
                        setState(() {
                          _errorMessage = null;
                          _imageBytes = null;
                          _result = null;
                        });
                      },
                    ),
                  ],

                  // Results
                  if (_result != null) ...[
                    const SizedBox(height: 20),
                    _buildResultSection(lang),
                  ],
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
        color: AppTheme.primaryGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(Icons.local_florist_rounded,
              size: 48, color: AppTheme.primaryGreen),
          const SizedBox(height: 12),
          Text(
            AppTranslations.translate(
              'Identify Any Plant',
              'किसी भी पौधे को पहचानें',
              'कोणत्याही वनस्पतीची ओळख करा',
              lang,
            ),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.translate(
              'Take a photo or upload an image of any plant.\nAI will identify the species, family, and provide details.',
              'किसी भी पौधे की तस्वीर लें या अपलोड करें।\nAI प्रजाति, परिवार और विवरण बताएगा।',
              'कोणत्याही वनस्पतीचा फोटो काढा किंवा अपलोड करा.\nAI प्रजाती, कुटुंब आणि तपशील सांगेल.',
              lang,
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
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
                Icon(Icons.local_florist_rounded,
                    size: 60, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'Capture or upload a plant image',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI will identify the plant species',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildResultSection(String lang) {
    final r = _result!;
    final name = r['commonName'] as String;
    final sciName = r['scientificName'] as String;
    final confidence = (r['confidence'] as double);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Plant name + confidence
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryGreen.withValues(alpha: 0.1),
                AppTheme.primaryGreen.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        if (sciName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            sciName,
                            style: TextStyle(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getConfidenceColor(confidence).withValues(alpha: 0.1),
                    ),
                    child: Text(
                      '${(confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _getConfidenceColor(confidence),
                      ),
                    ),
                  ),
                ],
              ),
              if ((r['category'] as String).isNotEmpty ||
                  (r['family'] as String).isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if ((r['category'] as String).isNotEmpty)
                      _buildChip(r['category'] as String, Icons.category_rounded, Colors.teal),
                    if ((r['family'] as String).isNotEmpty)
                      _buildChip(r['family'] as String, Icons.account_tree_rounded, Colors.indigo),
                  ],
                ),
              ],
              // Hindi / Marathi names
              if ((r['hindiName'] as String).isNotEmpty ||
                  (r['marathiName'] as String).isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    if ((r['hindiName'] as String).isNotEmpty)
                      Text('🇮🇳 ${r['hindiName']}',
                          style: const TextStyle(fontSize: 15)),
                    if ((r['marathiName'] as String).isNotEmpty)
                      Text('📍 ${r['marathiName']}',
                          style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ],
            ],
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

        const SizedBox(height: 16),

        // Description
        if ((r['description'] as String).isNotEmpty)
          _buildDetailCard(
            title: AppTranslations.translate('Description', 'विवरण', 'वर्णन', lang),
            content: r['description'] as String,
            icon: Icons.info_rounded,
            color: Colors.blue,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Uses
        if ((r['uses'] as String).isNotEmpty)
          _buildDetailCard(
            title: AppTranslations.translate('Uses', 'उपयोग', 'उपयोग', lang),
            content: r['uses'] as String,
            icon: Icons.healing_rounded,
            color: Colors.deepPurple,
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Growing conditions
        if ((r['growingConditions'] as String).isNotEmpty)
          _buildDetailCard(
            title: AppTranslations.translate('Growing Conditions', 'उगाने की स्थिति', 'वाढीची परिस्थिती', lang),
            content: r['growingConditions'] as String,
            icon: Icons.wb_sunny_rounded,
            color: Colors.orange,
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Season
        if ((r['season'] as String).isNotEmpty)
          _buildDetailCard(
            title: AppTranslations.translate('Season', 'मौसम', 'हंगाम', lang),
            content: r['season'] as String,
            icon: Icons.calendar_month_rounded,
            color: Colors.green,
          ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Fun fact
        if ((r['funFact'] as String).isNotEmpty)
          _buildDetailCard(
            title: AppTranslations.translate('Fun Fact', 'रोचक तथ्य', 'मजेशीर तथ्य', lang),
            content: r['funFact'] as String,
            icon: Icons.lightbulb_rounded,
            color: Colors.amber.shade700,
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

        const SizedBox(height: 24),

        // Scan again
        CustomButton(
          text: AppTranslations.translate('Identify Another Plant', 'दूसरा पौधा पहचानें', 'दुसरी वनस्पती ओळखा', lang),
          icon: Icons.refresh_rounded,
          onPressed: () {
            setState(() {
              _imageBytes = null;
              _result = null;
              _errorMessage = null;
            });
          },
        ).animate().fadeIn(delay: 550.ms),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.85) return Colors.green;
    if (confidence > 0.7) return Colors.orange;
    return Colors.red;
  }
}
