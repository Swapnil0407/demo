/// Disease detection screen with camera capture and AI analysis
library;

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/disease_provider.dart';
import '../providers/subscription_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/quota_bottom_sheet.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  State<DiseaseDetectionScreen> createState() => _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;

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
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() => _imageBytes = bytes);
        _processImage(bytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _processImage(Uint8List bytes) async {
    final diseaseProvider =
        Provider.of<DiseaseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.firebaseUser?.uid ?? '';

    final result = await diseaseProvider.processImage(
      imageBytes: bytes,
      userId: userId,
    );

    // Record scan against quota on success
    if (result != null && mounted) {
      final sub = Provider.of<SubscriptionProvider>(context, listen: false);
      sub.recordScan(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final diseaseProvider = Provider.of<DiseaseProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Disease Detection'),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Image preview or placeholder
                  _buildImageSection().animate().fadeIn(duration: 500.ms),

                  const SizedBox(height: 24),

                  // Action buttons
                  if (!diseaseProvider.isProcessing) ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Camera',
                            icon: Icons.camera_alt_rounded,
                            onPressed: () => _pickImage(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'Gallery',
                            icon: Icons.photo_library_rounded,
                            isOutlined: true,
                            onPressed: () => _pickImage(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),
                  ],

                  const SizedBox(height: 24),

                  // Processing state
                  if (diseaseProvider.isProcessing) ...[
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
                          'Analyzing plant image...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Our AI model is detecting diseases',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(),
                  ],

                  // Error
                  if (diseaseProvider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.errorRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: AppTheme.errorRed),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              diseaseProvider.errorMessage!,
                              style:
                                  const TextStyle(color: AppTheme.errorRed),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Results
                  if (diseaseProvider.detectionResult != null) ...[
                    _buildResultSection(diseaseProvider),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 250,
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
                Icon(Icons.add_a_photo_rounded,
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
                  'AI will detect diseases automatically',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildResultSection(DiseaseProvider provider) {
    final result = provider.detectionResult!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Plant Name Card (if identified)
        if (result.plantName != null && result.plantName!.isNotEmpty) ...[
          GlassCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_florist_rounded, 
                      color: AppTheme.primaryGreen, size: 24),
                    const SizedBox(width: 8),
                    const Text('Plant Identified',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        )),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  result.plantName!,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                if (result.plantInfo != null && result.plantInfo!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    result.plantInfo!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 16),
        ],
        
        // Confidence & Disease Name
        GlassCard(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Detected Disease',
                            style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          result.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _sourceBadge(result.source),
                      ],
                    ),
                  ),
                  // Confidence circle
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getConfidenceColor(result.confidence)
                          .withValues(alpha: 0.1),
                    ),
                    child: Text(
                      '${(result.confidence * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _getConfidenceColor(result.confidence),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

        const SizedBox(height: 16),

        // Cause
        _buildDetailCard(
          title: 'Cause',
          content: result.cause,
          icon: Icons.bug_report_rounded,
          color: Colors.red,
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Treatment
        _buildDetailCard(
          title: 'Treatment',
          content: result.treatment,
          icon: Icons.medical_services_rounded,
          color: Colors.blue,
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

        const SizedBox(height: 12),

        // Prevention
        _buildDetailCard(
          title: 'Prevention',
          content: result.prevention,
          icon: Icons.shield_rounded,
          color: AppTheme.primaryGreen,
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

        const SizedBox(height: 20),

        // Scan again button
        CustomButton(
          text: 'Scan Another Plant',
          icon: Icons.refresh_rounded,
          onPressed: () {
            provider.clearResult();
            setState(() => _imageBytes = null);
          },
        ).animate().fadeIn(delay: 500.ms),

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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

  // ── AI source badge ───────────────────────────────
  Widget _sourceBadge(String source) {
    final IconData icon;
    final String label;
    final Color color;
    switch (source) {
      case 'offline':
        icon  = Icons.memory_rounded;
        label = 'Offline AI';
        color = Colors.blue.shade700;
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
