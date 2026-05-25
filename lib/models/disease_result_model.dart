/// DiseaseResult — Strict response model for Gemini plant disease analysis.
/// Matches the STRICT JSON contract defined in GeminiService.analyzePlantImage().
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Parsed result from Gemini AI plant disease analysis
class DiseaseResult {
  final String disease;
  final String confidence; // e.g. "87%" or "High"
  final String treatment;
  final String fertilizerAdvice;
  final String organicAlternative;

  // Extended metadata (optional, populated when available)
  final String? plantName;
  final String? severity;
  final bool verified;
  final DateTime analyzedAt;

  const DiseaseResult({
    required this.disease,
    required this.confidence,
    required this.treatment,
    required this.fertilizerAdvice,
    required this.organicAlternative,
    this.plantName,
    this.severity,
    this.verified = false,
    required this.analyzedAt,
  });

  /// Confidence as double (0.0–1.0) parsed from string
  double get confidenceDouble {
    final cleaned = confidence.replaceAll('%', '').trim();
    final val = double.tryParse(cleaned);
    if (val != null) return val > 1 ? val / 100 : val;
    if (confidence.toLowerCase() == 'high') return 0.85;
    if (confidence.toLowerCase() == 'medium') return 0.60;
    if (confidence.toLowerCase() == 'low') return 0.35;
    return 0.50;
  }

  bool get isHealthy =>
      disease.toLowerCase().contains('healthy') ||
      disease.toLowerCase().contains('no disease');

  // ─── Factory constructors ──────────────────────────────────────

  /// Parse from Gemini strict JSON response map
  factory DiseaseResult.fromJson(Map<String, dynamic> json) {
    return DiseaseResult(
      disease: _sanitize(json['disease'] as String? ?? 'Unknown'),
      confidence: _sanitize(json['confidence'] as String? ?? '0%'),
      treatment: _sanitize(json['treatment'] as String? ?? 'Consult a local agronomist.'),
      fertilizerAdvice: _sanitize(json['fertilizerAdvice'] as String? ?? 'Apply balanced NPK fertilizer.'),
      organicAlternative: _sanitize(json['organicAlternative'] as String? ?? 'Neem oil spray as a natural alternative.'),
      plantName: json['plantName'] as String?,
      severity: json['severity'] as String?,
      verified: json['verified'] as bool? ?? false,
      analyzedAt: DateTime.now(),
    );
  }

  /// Parse from Firestore document
  factory DiseaseResult.fromFirestore(Map<String, dynamic> map) {
    return DiseaseResult(
      disease: map['disease'] ?? 'Unknown',
      confidence: map['confidence'] ?? '0%',
      treatment: map['treatment'] ?? '',
      fertilizerAdvice: map['fertilizerAdvice'] ?? '',
      organicAlternative: map['organicAlternative'] ?? '',
      plantName: map['plantName'],
      severity: map['severity'],
      verified: map['verified'] ?? false,
      analyzedAt: (map['analyzedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'disease': disease,
      'confidence': confidence,
      'treatment': treatment,
      'fertilizerAdvice': fertilizerAdvice,
      'organicAlternative': organicAlternative,
      if (plantName != null) 'plantName': plantName,
      if (severity != null) 'severity': severity,
      'verified': verified,
      'analyzedAt': Timestamp.fromDate(analyzedAt),
    };
  }

  /// Fallback when Gemini is offline
  factory DiseaseResult.offline() {
    return DiseaseResult(
      disease: 'Analysis Unavailable (Offline)',
      confidence: '0%',
      treatment: 'Please connect to the internet for AI-powered analysis.',
      fertilizerAdvice: 'Unable to fetch advice. Try again when online.',
      organicAlternative: 'Offline mode active.',
      analyzedAt: DateTime.now(),
    );
  }

  /// Fallback when quota is exceeded
  factory DiseaseResult.quotaExceeded() {
    return DiseaseResult(
      disease: 'Daily Limit Reached',
      confidence: 'N/A',
      treatment: 'You have reached the free scan limit (1500/day). Upgrade to Premium for unlimited scans.',
      fertilizerAdvice: 'Quota reset at midnight UTC.',
      organicAlternative: 'Consider upgrading to the Premium plan.',
      analyzedAt: DateTime.now(),
    );
  }

  @override
  String toString() =>
      'DiseaseResult(disease: $disease, confidence: $confidence)';

  // ─── Private helpers ───────────────────────────────────────────

  static String _sanitize(String s) {
    return s.trim().replaceAll(RegExp(r'[^\x20-\x7E\u0900-\u097F\u200B]'), '');
  }
}
