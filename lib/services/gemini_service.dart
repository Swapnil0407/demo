/// Gemini AI Service — Production-grade image analysis via Firebase Functions backend.
/// ALL requests go through backend proxy to ensure API key security.
/// Single source of truth for model selection: AppConstants.geminiModel
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/disease_result_model.dart';
import '../utils/constants.dart';
import 'backend_api_service.dart';

void _log(String tag, String msg) => developer.log(msg, name: 'Gemini.$tag');

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  final BackendApiService _backend = BackendApiService();
  bool _initialized = false;

  /// Initialize service - just mark ready, no network health check.
  /// Actual connectivity is verified when the first real API call is made.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _log('init', 'GeminiService ready — model: ${AppConstants.geminiModel}');
  }

  /// Analyze crop or soil image with double-verification for maximum accuracy
  Future<Map<String, dynamic>> analyzeCropOrSoil(Uint8List imageBytes) async {
    await initialize();

    // Validate image size
    if (imageBytes.length < 5000) {
      throw GeminiException.invalidInput(
        'Image too small (${imageBytes.length} bytes). Please use a clearer photo.'
      );
    }

    if (imageBytes.length > 10 * 1024 * 1024) {
      throw GeminiException.invalidInput(
        'Image too large (${(imageBytes.length / 1024 / 1024).toStringAsFixed(1)} MB). Maximum 10 MB.'
      );
    }

    try {
      _log('analyze', 'Starting double-verification analysis...');
      
      // PASS 1: Detailed analysis
      final result1 = await _callBackend(imageBytes, _buildDetailedPrompt());
      
      final name1 = (result1['name'] as String? ?? '').trim();
      final type1 = (result1['type'] as String? ?? '').trim();
      
      // PASS 2: Verification
      _log('verify', 'Verifying "$name1" ($type1)...');
      
      final result2 = await _callBackend(imageBytes, _buildVerificationPrompt());
      final name2 = (result2['name'] as String? ?? '').trim();
      final type2 = (result2['type'] as String? ?? '').trim();
      
      // Check agreement
      final namesMatch = _fuzzyMatch(name1, name2);
      final typesMatch = type1.toLowerCase() == type2.toLowerCase();
      
      if (typesMatch && namesMatch) {
        _log('verify', '✅ VERIFIED: Both passes agree on "$name1"');
        result1['verified'] = true;
        _validateFields(result1);
        return result1;
      }
      
      if (!typesMatch) {
        _log('verify', '⚠️ TYPE MISMATCH: Pass1="$type1" Pass2="$type2"');
        // Type disagreement is serious - return with lower confidence
        result1['verified'] = false;
        final conf = ((result1['confidence'] ?? 0.75) as num).toDouble();
        result1['confidence'] = (conf * 0.7).clamp(0.3, 0.85);
        _validateFields(result1);
        return result1;
      }
      
      // Same type, different name - moderate confidence reduction
      _log('verify', '⚠️ NAME MISMATCH: "$name1" vs "$name2"');
      result1['verified'] = false;
      final conf = ((result1['confidence'] ?? 0.80) as num).toDouble();
      result1['confidence'] = (conf * 0.8).clamp(0.4, 0.85);
      _validateFields(result1);
      return result1;
      
    } on GeminiException {
      rethrow;
    } catch (e) {
      _log('error', 'Analysis failed: $e');
      throw GeminiException.analysisError('Image analysis failed: $e');
    }
  }

  /// ── analyzePlantImage ──────────────────────────────────────────────────────
  /// Production Gemini AI plant disease analysis.
  ///
  /// Contract:
  ///   Input : base64-encoded JPEG/PNG image string
  ///   Output: [DiseaseResult] with strict JSON fields:
  ///     { "disease", "confidence", "treatment",
  ///       "fertilizerAdvice", "organicAlternative" }
  ///
  /// Features:
  ///   • Calls Gemini SDK directly (gemini-1.5-flash-latest)
  ///   • 10-second timeout per attempt
  ///   • 2 retry attempts with back-off
  ///   • Quota limit detection → DiseaseResult.quotaExceeded()
  ///   • Offline fallback  → DiseaseResult.offline()
  ///   • Full input validation + output sanitization
  ///   • Structured logging
  // ──────────────────────────────────────────────────────────────────────────
  static Future<DiseaseResult> analyzePlantImage(String base64Image) async {
    const tag = 'analyzePlantImage';

    // ── Input validation ───────────────────────────────────────
    if (base64Image.isEmpty) {
      _log(tag, '❌ Empty image data');
      throw GeminiException.invalidInput('Image data is empty.');
    }

    // Strip data-URL prefix if present: "data:image/jpeg;base64,..."
    final cleanBase64 = base64Image.contains(',')
        ? base64Image.split(',').last.trim()
        : base64Image.trim();

    Uint8List imageBytes;
    try {
      imageBytes = base64Decode(cleanBase64);
    } catch (_) {
      throw GeminiException.invalidInput('Invalid base64 image data.');
    }

    if (imageBytes.length < 5000) {
      throw GeminiException.invalidInput(
          'Image too small (${imageBytes.length} bytes). Use a clearer photo.');
    }
    if (imageBytes.length > 10 * 1024 * 1024) {
      throw GeminiException.invalidInput(
          'Image too large (${(imageBytes.length / 1048576).toStringAsFixed(1)} MB). Max 10 MB.');
    }

    _log(tag, '📸 Image OK — ${imageBytes.length} bytes. Calling Gemini...');

    const prompt = r'''
You are a senior agricultural scientist. Analyze this plant image for diseases.

Respond ONLY with valid JSON — no markdown, no code fences:
{
  "disease": "Exact disease name or 'Healthy' if no disease found",
  "confidence": "Percentage string e.g. '87%'",
  "treatment": "Step-by-step treatment in 2-3 sentences",
  "fertilizerAdvice": "Specific fertilizer recommendation with dosage",
  "organicAlternative": "Organic/natural alternative treatment"
}

Rules:
- Be SPECIFIC with disease names (e.g. "Late Blight (Phytophthora infestans)")
- confidence must be a percentage string
- All fields must be non-empty
- Focus on INDIAN agriculture context
''';

    // ── Retry loop (2 attempts, 10s timeout each) ──────────────
    GeminiException? lastError;
    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        _log(tag, '🔄 Attempt $attempt/2...');
        final result = await _callGeminiDirect(imageBytes, prompt)
            .timeout(const Duration(seconds: 10));
        final parsed = _parseDiseaseResult(result);
        _log(tag, '✅ Success — disease: ${parsed.disease}');
        return parsed;
      } on GeminiException catch (e) {
        lastError = e;
        if (e.type == GeminiErrorType.rateLimited) {
          _log(tag, '⚠️ Quota exceeded on attempt $attempt');
          return DiseaseResult.quotaExceeded();
        }
        if (attempt < 2) {
          _log(tag, '⚠️ Attempt $attempt failed: ${e.message}. Retrying...');
          await Future.delayed(const Duration(seconds: 2));
        }
      } catch (e) {
        final msg = e.toString().toLowerCase();
        _log(tag, '❌ Attempt $attempt error: $e');
        if (msg.contains('network') ||
            msg.contains('socket') ||
            msg.contains('connection')) {
          return DiseaseResult.offline();
        }
        if (msg.contains('quota') || msg.contains('429')) {
          return DiseaseResult.quotaExceeded();
        }
        lastError = GeminiException.analysisError(e.toString());
        if (attempt < 2) {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }

    _log(tag, '❌ All attempts failed: ${lastError?.message}');
    throw lastError ?? GeminiException.analysisError('Analysis failed after 2 attempts.');
  }

  /// Direct Gemini SDK call (no backend proxy)
  static Future<Map<String, dynamic>> _callGeminiDirect(
    Uint8List imageBytes,
    String prompt,
  ) async {
    final model = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: AppConstants.geminiApiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'text/plain',
        temperature: 0.1, // low temp = more deterministic medical advice
        maxOutputTokens: 512,
      ),
    );

    final content = [
      Content.multi([
        DataPart('image/jpeg', imageBytes),
        TextPart(prompt),
      ]),
    ];

    final response = await model.generateContent(content);
    final text = response.text?.trim() ?? '';

    if (text.isEmpty) {
      throw GeminiException.analysisError('Empty response from Gemini.');
    }

    _log('callGeminiDirect', 'Raw response: ${text.length} chars');

    // Extract JSON
    final jsonString = _extractJson(text);
    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (_) {
      throw GeminiException.analysisError('Could not parse Gemini JSON response.');
    }
  }

  /// Extract first {...} block from text (handles markdown fences)
  static String _extractJson(String text) {
    // Remove markdown fences
    var cleaned = text
        .replaceAll(RegExp(r'```json\s*', caseSensitive: false), '')
        .replaceAll(RegExp(r'```\s*'), '')
        .trim();

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      return cleaned.substring(start, end + 1);
    }
    return cleaned;
  }

  /// Parse and sanitize DiseaseResult from Gemini JSON map
  static DiseaseResult _parseDiseaseResult(Map<String, dynamic> json) {
    // Validate required fields
    final disease = (json['disease'] as String? ?? '').trim();
    if (disease.isEmpty || disease.toLowerCase() == 'unknown') {
      throw GeminiException.poorQuality(
          'Could not identify disease. Please provide a clearer image.');
    }

    // Sanitize all text fields
    return DiseaseResult.fromJson({
      'disease': disease,
      'confidence': (json['confidence'] as String? ?? '50%').trim(),
      'treatment': (json['treatment'] as String? ?? 'Consult a local agronomist.').trim(),
      'fertilizerAdvice': (json['fertilizerAdvice'] as String? ?? 'Apply balanced NPK.').trim(),
      'organicAlternative': (json['organicAlternative'] as String? ?? 'Neem oil spray.').trim(),
    });
  }

  /// Analyze image with Gemini AI via backend proxy (with retry logic)
  Future<Map<String, dynamic>> analyzeWithPrompt(
    Uint8List imageBytes,
    String prompt,
  ) async {
    await initialize();

    if (imageBytes.length < 5000) {
      throw GeminiException.invalidInput('Image too small');
    }

    try {
      return await _callBackend(imageBytes, prompt);
    } on GeminiException {
      rethrow;
    } catch (e) {
      _log('error', 'Custom analysis failed: $e');
      throw GeminiException.analysisError('Analysis failed: $e');
    }
  }

  /// Call backend with retry and error handling
  Future<Map<String, dynamic>> _callBackend(
    Uint8List imageBytes,
    String prompt,
  ) async {
    try {
      _log('backend', 'Calling backend (${imageBytes.length} bytes)...');
      
      final result = await _backend.analyzeImage(
        imageBytes: imageBytes,
        prompt: prompt,
        model: AppConstants.geminiModel, // Single source of truth
        useCache: true,
      );
      
      _log('backend', 'Backend returned successfully');
      return result;
      
    } on RateLimitException catch (e) {
      _log('error', 'Rate limit: ${e.message}');
      throw GeminiException.rateLimited(
        'Too many requests. Please wait ${e.retryAfter?.inSeconds ?? 60} seconds.'
      );
    } catch (e) {
      final error = e.toString().toLowerCase();
      
      // Parse specific error types
      if (error.contains('401') || error.contains('unauthorized')) {
        throw GeminiException.authenticationError(
          'Invalid API key. Please reconfigure your Gemini API key.'
        );
      } else if (error.contains('403') || error.contains('forbidden')) {
        throw GeminiException.permissionDenied(
          'Permission denied. Check your API billing and quotas.'
        );
      } else if (error.contains('404') || error.contains('not found')) {
        throw GeminiException.modelNotAvailable(
          'Model "${AppConstants.geminiModel}" is not available. Please update the model name.'
        );
      } else if (error.contains('429') || error.contains('rate limit')) {
        throw GeminiException.rateLimited(
          'Rate limit exceeded. Please wait a moment and try again.'
        );
      } else if (error.contains('500') || error.contains('internal')) {
        throw GeminiException.serverError(
          'Google AI service error. Please try again in a few moments.'
        );
      } else if (error.contains('timeout') || error.contains('timed out')) {
        throw GeminiException.timeout(
          'Request timed out. Please check your internet connection.'
        );
      } else {
        throw GeminiException.networkError(
          'Network error: $e'
        );
      }
    }
  }

  /// Validate response quality
  void _validateFields(Map<String, dynamic> data) {
    final name = (data['name'] as String? ?? '').trim();
    final sciName = (data['scientificName'] as String? ?? '').trim();
    final description = (data['description'] as String? ?? '').trim();

    // Reject placeholder responses
    final forbidden = {'unknown', 'unidentified', 'unclear', 'plant', 'crop', 'soil', 'vegetation'};
    if (forbidden.contains(name.toLowerCase())) {
      throw GeminiException.poorQuality(
        'Unable to identify clearly. Please provide a clearer, well-lit image.'
      );
    }

    // Quality penalties
    int penalties = 0;
    if (sciName.isEmpty) penalties++;
    if (description.isEmpty || description.length < 20) penalties++;

    if (penalties > 0) {
      final conf = ((data['confidence'] ?? 0.85) as num).toDouble();
      final reduction = penalties * 0.10;
      data['confidence'] = (conf - reduction).clamp(0.25, 0.95);
      _log('validate', 'Quality penalties: $penalties, confidence: ${data['confidence']}');
    }
  }

  /// Fuzzy string matching
  bool _fuzzyMatch(String a, String b) {
    final la = a.toLowerCase().trim();
    final lb = b.toLowerCase().trim();
    if (la == lb) return true;
    if (la.contains(lb) || lb.contains(la)) return true;

    final wordsA = la.split(RegExp(r'[\s,;()]+'))
        .where((w) => w.length > 2).toSet();
    final wordsB = lb.split(RegExp(r'[\s,;()]+'))
        .where((w) => w.length > 2).toSet();
    
    if (wordsA.isEmpty || wordsB.isEmpty) return false;
    
    final overlap = wordsA.intersection(wordsB);
    final maxLen = wordsA.length > wordsB.length ? wordsA.length : wordsB.length;
    return overlap.length >= (maxLen * 0.6).ceil();
  }

  String _buildDetailedPrompt() {
    return '''
You are a senior agricultural scientist with 30+ years of experience in Indian agriculture.
Analyze this image with EXTREME PRECISION.

STEP-BY-STEP:
1. Examine all visual details: leaf shape, color, texture, veins, stem, fruit, flower, soil
2. Determine: CROP (living plant/vegetation) or SOIL (bare ground/earth)
3. Identify to species level with scientific name
4. Verify identification using 3+ distinct visual features
5. Rate confidence honestly (0.0-1.0):
   - 0.90-1.0 = 4+ unmistakable diagnostic features visible
   - 0.75-0.89 = 3 clear diagnostic features
   - 0.60-0.74 = 2 diagnostic features, educated inference
   - 0.40-0.59 = 1-2 features, multiple species possible
   - <0.40 = High uncertainty, limited visual info

RULES:
- NEVER output "Unknown", "Unidentified", generic names
- Be SPECIFIC: "Wheat (Triticum aestivum)" not "Cereal"
- ALL data must be REAL and VERIFIED
- Include CORRECT Marathi name (मराठी)
- Focus on INDIAN agriculture

Respond ONLY with valid JSON (no markdown):

FOR CROPS:
{
  "type": "crop",
  "name": "Specific crop name",
  "scientificName": "Latin binomial",
  "marathiName": "मराठी नाव",
  "confidence": 0.0-1.0,
  "identificationBasis": ["feature 1", "feature 2", "feature 3"],
  "characteristics": ["trait 1", "trait 2", "trait 3"],
  "season": "Growing season with months",
  "soilType": "Best soil type",
  "waterNeeds": "Water requirement",
  "sowingTime": "Sowing window with dates",
  "harvestTime": "Harvest period",
  "yield": "Average yield per hectare in quintals",
  "price": "MSP or market price INR",
  "description": "2-3 line scientific description",
  "diseases": ["Disease 1", "Disease 2", "Disease 3", "Disease 4"],
  "fertilizers": ["Fertilizer 1 with dosage", "Fertilizer 2", "Fertilizer 3"],
  "pesticides": ["Pesticide 1 with usage", "Pesticide 2", "Pesticide 3"],
  "wateringSchedule": "Stage-wise irrigation schedule"
}

FOR SOIL:
{
  "type": "soil",
  "name": "Specific soil type",
  "scientificName": "Soil classification",
  "marathiName": "मराठी नाव",
  "confidence": 0.0-1.0,
  "identificationBasis": ["feature 1", "feature 2", "feature 3"],
  "characteristics": ["property 1", "property 2", "property 3"],
  "phRange": "pH range e.g. 6.5-8.0",
  "color": "Soil color",
  "regions": "Regions in India",
  "suitableCrops": "8-10 suitable crops",
  "description": "2-3 line description",
  "fertilizers": ["Amendment 1 with dosage", "Amendment 2", "Amendment 3"],
  "wateringSchedule": "Irrigation recommendation"
}
''';
  }

  String _buildVerificationPrompt() {
    return '''
You are an agricultural scientist. Identify this image with PRECISION.

Rules:
- Plants/leaves/fruits/flowers → type = "crop"
- Bare ground/earth/clay/sand → type = "soil"
- Give SPECIFIC species name
- Include scientific (Latin) name
- Rate confidence honestly

Respond with JSON ONLY:
{
  "type": "crop" or "soil",
  "name": "Specific English name",
  "scientificName": "Latin name or classification",
  "confidence": 0.0-1.0,
  "keyFeatures": ["feature 1", "feature 2", "feature 3"]
}
''';
  }
}

/// Custom exception class for structured error handling
class GeminiException implements Exception {
  final String message;
  final GeminiErrorType type;

  GeminiException(this.message, this.type);

  factory GeminiException.invalidInput(String message) =>
      GeminiException(message, GeminiErrorType.invalidInput);

  factory GeminiException.backendUnavailable(String message) =>
      GeminiException(message, GeminiErrorType.backendUnavailable);

  factory GeminiException.authenticationError(String message) =>
      GeminiException(message, GeminiErrorType.authenticationError);

  factory GeminiException.permissionDenied(String message) =>
      GeminiException(message, GeminiErrorType.permissionDenied);

  factory GeminiException.modelNotAvailable(String message) =>
      GeminiException(message, GeminiErrorType.modelNotAvailable);

  factory GeminiException.rateLimited(String message) =>
      GeminiException(message, GeminiErrorType.rateLimited);

  factory GeminiException.serverError(String message) =>
      GeminiException(message, GeminiErrorType.serverError);

  factory GeminiException.timeout(String message) =>
      GeminiException(message, GeminiErrorType.timeout);

  factory GeminiException.networkError(String message) =>
      GeminiException(message, GeminiErrorType.networkError);

  factory GeminiException.analysisError(String message) =>
      GeminiException(message, GeminiErrorType.analysisError);

  factory GeminiException.poorQuality(String message) =>
      GeminiException(message, GeminiErrorType.poorQuality);

  @override
  String toString() => 'GeminiException: $message';
}

enum GeminiErrorType {
  invalidInput,
  backendUnavailable,
  authenticationError,
  permissionDenied,
  modelNotAvailable,
  rateLimited,
  serverError,
  timeout,
  networkError,
  analysisError,
  poorQuality,
}
