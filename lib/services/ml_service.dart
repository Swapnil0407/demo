/// ML Service — Dual-Engine Plant Disease Detection
/// ─────────────────────────────────────────────────────────────────
/// PRIMARY   : Gemini 2.0 Flash (online, via GeminiService proxy)
/// SECONDARY : TFLite (offline, PlantVillage MobileNetV2 — 38 classes)
///
/// Platform guard:
///   Android / iOS  → TFLite available
///   Web / desktop  → TFLite skipped; Gemini-only
///
/// Asset paths (must be declared in pubspec.yaml):
///   assets/models/plant_disease_model.tflite
///   assets/models/labels.txt
library;

import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/disease_model.dart';
import 'gemini_service.dart';

void _log(String msg) => developer.log(msg, name: 'MLService');

// ─────────────────────── Constants ────────────────────────────────
const _modelPath  = 'assets/models/plant_disease_model.tflite';
const _labelsPath = 'assets/models/labels.txt';
const _inputSize  = 224; // MobileNetV2 input size (px)
const _numClasses = 38;  // PlantVillage class count

// ─────────────────────── MLService ────────────────────────────────
class MLService {
  // ── Singleton ───────────────────────────────────────────────────
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  // State
  bool _isModelLoaded = false;
  bool _tfliteReady   = false;
  Interpreter? _interpreter;
  List<String>  _labels = [];

  final GeminiService _geminiService = GeminiService();

  // ── Load model ──────────────────────────────────────────────────

  /// Load TFLite interpreter + label file.
  /// Safe to call multiple times — loads only once.
  Future<void> loadModel() async {
    if (_isModelLoaded) return;

    if (kIsWeb) {
      _log('Web platform — TFLite skipped, Gemini-only mode');
      _isModelLoaded = true;
      return;
    }

    try {
      final options = InterpreterOptions()..threads = 2;
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);

      final inTensor  = _interpreter!.getInputTensor(0);
      final outTensor = _interpreter!.getOutputTensor(0);
      _log('Input tensor  shape: ${inTensor.shape}  type: ${inTensor.type}');
      _log('Output tensor shape: ${outTensor.shape} type: ${outTensor.type}');

      final raw = await rootBundle.loadString(_labelsPath);
      _labels = raw.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      _log('Loaded ${_labels.length} labels');

      if (_labels.length != _numClasses) {
        _log('⚠️ Expected $_numClasses labels, got ${_labels.length}');
      }

      _tfliteReady   = true;
      _isModelLoaded = true;
      _log('✅ TFLite model ready');
    } catch (e) {
      _log('⚠️ TFLite load failed: $e — Gemini-only fallback');
      _tfliteReady   = false;
      _isModelLoaded = true; // mark loaded so Gemini path proceeds
    }
  }

  // ── TFLite inference ────────────────────────────────────────────

  /// Run offline TFLite inference on raw JPEG/PNG bytes.
  /// Returns: { disease, confidence (0-1), source: "offline", rawLabel }
  Future<Map<String, dynamic>> predictDisease(Uint8List imageBytes) async {
    if (!_tfliteReady || _interpreter == null) {
      throw Exception('TFLite model not ready');
    }

    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Failed to decode image');
    final resized = img.copyResize(decoded, width: _inputSize, height: _inputSize);

    // Build input [1, 224, 224, 3] Float32 normalised to [0, 1]
    final input = List.generate(
      1,
      (_) => List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            return <double>[pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
          },
        ),
      ),
    );

    final output = List.generate(1, (_) => List.filled(_numClasses, 0.0));
    _interpreter!.run(input, output);

    final probs = output[0];
    int    bestIdx  = 0;
    double bestProb = probs[0];
    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > bestProb) { bestProb = probs[i]; bestIdx = i; }
    }

    final rawLabel   = bestIdx < _labels.length ? _labels[bestIdx] : 'Unknown';
    final confidence = bestProb.clamp(0.0, 1.0);
    final disease    = _formatLabel(rawLabel);

    _log('TFLite: $disease (${(confidence * 100).toStringAsFixed(1)}%) '
        '[idx=$bestIdx raw=$rawLabel]');

    return {
      'disease'   : disease,
      'confidence': confidence,
      'source'    : 'offline',
      'rawLabel'  : rawLabel,
    };
  }

  // ── Main public methods ─────────────────────────────────────────

  /// Full disease detection:
  ///   1. Gemini AI  (online, detailed)
  ///   2. TFLite     (offline, 38-class PlantVillage)
  ///   3. Error model (graceful degradation)
  Future<DiseaseModel> detectDisease({
    required Uint8List imageBytes,
    required String imageUrl,
    required String userId,
  }) async {
    if (!_isModelLoaded) await loadModel();

    // ── Path 1: Gemini (online) ──
    try {
      await _geminiService.initialize();
      _log('Attempting Gemini disease detection...');
      final result = await _analyzeDiseaseWithGemini(imageBytes);
      _log('✅ Gemini: ${result['name']}');
      return DiseaseModel(
        id         : const Uuid().v4(),
        name       : result['name']       ?? 'Unknown Disease',
        confidence : ((result['confidence'] ?? 0.80) as num).toDouble().clamp(0.0, 1.0),
        cause      : result['cause']      ?? 'Could not determine cause.',
        treatment  : result['treatment']  ?? 'Consult a local agricultural expert.',
        prevention : result['prevention'] ?? 'Maintain good crop hygiene practices.',
        plantName  : result['plantName'],
        plantInfo  : result['plantInfo'],
        imageUrl   : imageUrl,
        userId     : userId,
        source     : 'gemini',
      );
    } catch (geminiError) {
      _log('Gemini failed: $geminiError');

      // ── Path 2: TFLite (offline) ──
      if (_tfliteReady && !kIsWeb) {
        try {
          _log('Attempting TFLite offline detection...');
          final tf = await predictDisease(imageBytes);
          final diseaseName = tf['disease'] as String;
          final confidence  = tf['confidence'] as double;
          final rawLabel    = tf['rawLabel']   as String? ?? '';
          _log('✅ TFLite: $diseaseName');
          return DiseaseModel(
            id         : const Uuid().v4(),
            name       : diseaseName,
            confidence : confidence,
            cause      : _getOfflineCause(rawLabel),
            treatment  : _getOfflineTreatment(rawLabel),
            prevention : _getOfflinePrevention(rawLabel),
            plantName  : _getPlantFromLabel(rawLabel),
            plantInfo  : 'Identified offline using PlantVillage MobileNetV2 model.',
            imageUrl   : imageUrl,
            userId     : userId,
            source     : 'offline',
          );
        } catch (tflError) {
          _log('TFLite failed: $tflError');
        }
      }

      // ── Path 3: Graceful error ──
      return _fallbackDetection(imageUrl, userId, geminiError.toString());
    }
  }

  /// Disease-specific prompt for Gemini AI - Enhanced for maximum diagnostic accuracy
  static const _diseasePrompt = '''
You are an expert plant pathologist with 30+ years of agricultural experience and a PhD in Plant Pathology.
Analyze this plant image for disease detection with CLINICAL PRECISION.

⚠️ DIAGNOSTIC ACCURACY MANDATE:
- This is a MEDICAL DIAGNOSIS for plants — accuracy is critical
- You will be PENALIZED for false positives (calling healthy plants diseased)
- You will be PENALIZED for misdiagnosis (wrong disease identification)
- NEVER guess — if uncertain, state "Insufficient Visual Evidence" with low confidence
- Every diagnosis must be based on VISIBLE symptoms, not speculation

🔬 SYSTEMATIC DIAGNOSTIC PROTOCOL:
1. **Plant Identification** (MANDATORY FIRST STEP):
   - Identify the plant species (common + scientific name)
   - Verify: leaf shape, arrangement, plant structure
   - Note the plant family (e.g., Solanaceae, Poaceae)
   
2. **Image Quality Assessment**:
   - Is the image clear enough to see disease symptoms?
   - Are leaves, stems, or fruits visible in sufficient detail?
   - If too blurry/dark, reduce confidence significantly
   
3. **Visual Symptom Analysis** (examine ALL visible plant parts):
   - **Leaves**: spots (color, size, shape, pattern), wilting, curling, discoloration, necrosis, chlorosis
   - **Stems**: lesions, cankers, discoloration, rot, abnormal growth
   - **Fruits**: rot, spots, mold, deformation
   - **Overall**: stunting, abnormal growth patterns, presence of pathogens (visible mold, rust, etc.)

4. **Differential Diagnosis**:
   - List all visible symptoms
   - Match symptoms to known disease patterns
   - Rule out: nutrient deficiency, pest damage, environmental stress
   - If symptoms are ambiguous, consider multiple possibilities

5. **Disease Identification**:
   - If 3+ specific disease symptoms are visible → Identify the EXACT disease
   - If 1-2 symptoms only → State "Possible [Disease Name]" with moderate confidence (0.4-0.6)
   - If NO disease symptoms visible → Report "Healthy Plant" or "No Disease Detected"
   - NEVER diagnose without visible symptoms

6. **Confidence Rating** (STRICT SCALE):
   - 0.85-1.0 = Multiple diagnostic symptoms clearly visible + pathogen identification certain
   - 0.70-0.84 = 3+ diagnostic symptoms match disease pattern
   - 0.50-0.69 = 2 symptoms match, reasonable inference
   - 0.30-0.49 = 1 symptom visible but uncertain, multiple diseases possible
   - 0.15-0.29 = Very limited symptom visibility, highly uncertain
   - <0.15 = Image too poor to diagnose

🚫 CRITICAL RULES:
- ALWAYS identify the plant species FIRST
- Provide 2-3 lines of plant information (family, uses, importance)
- Be MAXIMALLY SPECIFIC with disease names: "Tomato Late Blight (Phytophthora infestans)" NOT "Blight"
- Include the scientific pathogen name (fungus/bacteria/virus) when identified
- If plant looks HEALTHY with NO visible symptoms → confidently report "Healthy Plant" or "No Disease Detected"
- For diseased plants, provide PRACTICAL treatments available in India
- Include both chemical (with exact dosages) and organic treatment options
- Preventive measures should be scientifically sound and crop-specific
- ALL data must be VERIFIED and REAL — no placeholder text

Respond ONLY with valid JSON (no markdown fences):
{
  "plantName": "Common plant name (e.g., Tomato, Wheat, Mango)",
  "plantInfo": "Brief 2-3 line info: plant family, agricultural importance, common uses",
  "name": "EXACT disease name with pathogen (e.g., 'Tomato Late Blight (Phytophthora infestans)') OR 'Healthy Plant' OR 'No Disease Detected'",
  "confidence": 0.0 to 1.0,
  "cause": "Detailed scientific cause: pathogen name, taxonomy, environmental conditions that favor it, transmission method, infection process",
  "treatment": "STEP-BY-STEP treatment protocol: 1) Chemical sprays (exact product names, concentrations e.g., 'Mancozeb 75% WP @ 2.5g/liter'), 2) Organic alternatives (neem oil, copper sulfate), 3) Application timing, 4) Number of applications",
  "prevention": "Comprehensive prevention: 1) Resistant varieties (list cultivar names if known), 2) Cultural practices (spacing, pruning, sanitation), 3) Crop rotation schemes, 4) Field hygiene, 5) Early detection methods"
}
''';

  // ────────────── Plant Type Identification ──────────────────────

  static const _plantIdentifyPrompt = '''
You are a world-class botanist and taxonomist with 30+ years of field experience and expertise in Indian flora.
Identify the plant in this image with MAXIMUM BOTANICAL PRECISION.

⚠️ TAXONOMIC ACCURACY MANDATE:
- This is a SCIENTIFIC IDENTIFICATION — accuracy is paramount
- You will be PENALIZED for vague, generic identifications
- You MUST identify to species level when morphological features are visible
- If truly unable to determine species, identify to genus or family level with appropriate confidence
- NEVER fabricate or guess scientific names — only provide what you can verify from visible features

🔬 SYSTEMATIC IDENTIFICATION PROTOCOL:

1. **Preliminary Assessment**:
   - Is this actually a plant? (If not a plant, set type="not_plant")
   - Image quality: Can you see diagnostic features clearly?
   - What plant parts are visible? (leaves, stem, flowers, fruits, roots)

2. **Morphological Analysis** (examine visible features):
   - **Leaves**: 
     * Shape (ovate, lanceolate, cordate, linear, etc.)
     * Margin (entire, serrate, dentate, lobed)
     * Venation pattern (pinnate, palmate, parallel)
     * Arrangement (alternate, opposite, whorled)
     * Texture (smooth, hairy, waxy)
     * Color and any markings
   - **Stem**:
     * Type (herbaceous, woody, semi-woody)
     * Color, texture, branching pattern
   - **Flowers** (if visible):
     * Color, size, petal number, arrangement
     * Inflorescence type
   - **Fruits** (if visible):
     * Type (berry, drupe, capsule, etc.), color, size

3. **Taxonomic Identification**:
   - Start with Family → Genus → Species
   - Use diagnostic features for each level
   - Cross-check morphology with known species
   - Verify against common plants in India

4. **Confidence Assessment** (STRICT SCALE):
   - 0.90-1.0 = Flower/fruit visible + leaf morphology matches uniquely
   - 0.75-0.89 = Multiple diagnostic vegetative features visible
   - 0.60-0.74 = Leaf shape + 1-2 other features visible
   - 0.40-0.59 = Limited features visible, educated inference
   - 0.20-0.39 = Very few diagnostic features, multiple possibilities
   - <0.20 = Cannot identify reliably

🚫 FORBIDDEN:
- NEVER output generic names: "Plant", "Tree", "Flower", "Herb" as the identification
- NEVER use "Unknown", "Unidentified", or placeholder text
- NEVER fabricate scientific names — if unsure, provide family/genus level ID with lower confidence
- NEVER guess wildly — be honest about uncertainty

✅ REQUIRED OUTPUT:
- **Common name**: Specific species name (Hindi/English as commonly known in India)
- **Scientific name**: Valid binomial nomenclature (Genus species)
- **Regional names**: Hindi AND Marathi (Devanagari script) — verify accuracy
- **Family**: Correct botanical family
- **Category**: Precise classification (e.g., Herb/Shrub/Tree/Climber)
- **Information**: REAL botanical and agricultural data — no placeholders

Respond ONLY with valid JSON (no markdown fences):
{
  "type": "plant" or "not_plant",
  "commonName": "Precise English/Hindi common name",
  "scientificName": "Genus species (Author) — VALID binomial Latin name only",
  "hindiName": "हिन्दी नाम in Devanagari",
  "marathiName": "मराठी नाव in Devanagari",
  "family": "Correct botanical family name (e.g., Solanaceae, Poaceae, Fabaceae)",
  "category": "Tree / Shrub / Herb / Climber / Grass / Fern / Succulent",
  "confidence": 0.0 to 1.0,
  "description": "2-3 sentence scientific description: morphological characteristics, distribution, habitat",
  "uses": "Verified uses: medicinal (with traditional/scientific basis), culinary (specific uses), agricultural (crop/fodder), ornamental (landscape use), economic importance",
  "growingConditions": "Specific requirements: soil type (pH, texture), water needs (drought/moisture tolerant), light (full sun/partial shade/shade), temperature range, hardiness zones in India",
  "season": "Growing season and flowering/fruiting period in Indian climate (specify months and regions)",
  "funFact": "One scientifically accurate or culturally significant fact about this plant"
}
''';

  /// Identify plant (Gemini only — TFLite model is disease-specific)
  Future<Map<String, dynamic>> identifyPlant({
    required Uint8List imageBytes,
  }) async {
    if (!_isModelLoaded) await loadModel();

    await _geminiService.initialize();
    final raw = await _geminiService.analyzeWithPrompt(imageBytes, _plantIdentifyPrompt);

    return {
      'type'             : (raw['type']              as String? ?? 'plant').trim(),
      'commonName'       : (raw['commonName']        as String? ?? raw['name'] as String? ?? 'Unknown Plant').trim(),
      'scientificName'   : (raw['scientificName']    as String? ?? '').trim(),
      'hindiName'        : (raw['hindiName']         as String? ?? '').trim(),
      'marathiName'      : (raw['marathiName']       as String? ?? '').trim(),
      'family'           : (raw['family']            as String? ?? '').trim(),
      'category'         : (raw['category']          as String? ?? '').trim(),
      'confidence'       : ((raw['confidence'] ?? 0.80) as num).toDouble().clamp(0.0, 1.0),
      'description'      : (raw['description']       as String? ?? '').trim(),
      'uses'             : (raw['uses']              as String? ?? '').trim(),
      'growingConditions': (raw['growingConditions'] as String? ?? '').trim(),
      'season'           : (raw['season']            as String? ?? '').trim(),
      'funFact'          : (raw['funFact']           as String? ?? '').trim(),
    };
  }

  // ── Dispose ─────────────────────────────────────────────────────

  void dispose() {
    _interpreter?.close();
    _interpreter   = null;
    _tfliteReady   = false;
    _isModelLoaded = false;
    _log('Interpreter closed');
  }

  // ── Private helpers ─────────────────────────────────────────────

  Future<Map<String, dynamic>> _analyzeDiseaseWithGemini(Uint8List imageBytes) async {
    await _geminiService.initialize();
    final result = await _geminiService.analyzeWithPrompt(imageBytes, _diseasePrompt);
    return _extractDiseaseFields(result);
  }

  Map<String, dynamic> _extractDiseaseFields(Map<String, dynamic> data) {
    return {
      'name'      : (data['name']       as String? ?? 'Unknown Disease').trim(),
      'confidence': ((data['confidence'] ?? 0.80) as num).toDouble().clamp(0.0, 1.0),
      'cause'     : (data['cause']      as String? ?? data['description'] as String? ?? '').trim(),
      'treatment' : (data['treatment']  as String? ?? '').trim(),
      'prevention': (data['prevention'] as String? ?? '').trim(),
      'plantName' : (data['plantName']  as String? ?? 'Unknown Plant').trim(),
      'plantInfo' : (data['plantInfo']  as String? ?? '').trim(),
    };
  }

  /// Convert raw PlantVillage label to human-readable string.
  /// "Tomato___Late_blight" → "Tomato — Late Blight"
  String _formatLabel(String raw) {
    final parts = raw.split('___');
    if (parts.length < 2) return _toTitle(raw.replaceAll('_', ' '));
    final plant   = _toTitle(parts[0].replaceAll('_', ' '));
    final disease = _toTitle(parts[1].replaceAll('_', ' '));
    return '$plant — $disease';
  }

  String _toTitle(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');

  String _getPlantFromLabel(String raw) =>
      raw.contains('___') ? _toTitle(raw.split('___')[0].replaceAll('_', ' ')) : 'Unknown';

  String _getOfflineCause(String raw) {
    final l = raw.toLowerCase();
    if (l.contains('healthy'))           { return 'Plant appears healthy — no disease detected.'; }
    if (l.contains('blight'))            { return 'Caused by fungal or oomycete pathogens. Favored by humid, wet conditions; spreads via wind-borne spores.'; }
    if (l.contains('rust'))              { return 'Caused by Puccinia spp. fungus. Spreads via airborne urediniospores in warm, humid weather.'; }
    if (l.contains('bacterial'))         { return 'Caused by bacterial pathogens. Spreads via water splashing, contaminated tools, and insect vectors.'; }
    if (l.contains('mildew'))            { return 'Caused by obligate fungal parasites (Erysiphe / Podosphaera spp.). Thrives in warm dry conditions with high relative humidity.'; }
    if (l.contains('mosaic') || l.contains('virus') || l.contains('curl')) {
      return 'Caused by plant viruses transmitted by aphids or whiteflies.';
    }
    if (l.contains('scab'))              { return 'Caused by Venturia inaequalis. Spreads by spores in wet, cool spring weather.'; }
    if (l.contains('spot'))              { return 'Caused by fungal pathogens. Spreads via rain splash and wind.'; }
    if (l.contains('rot'))               { return 'Caused by fungal or bacterial pathogens. Favored by high moisture and poor drainage.'; }
    if (l.contains('esca') || l.contains('measles')) {
      return 'Caused by wood-decaying fungal complex. Enters through pruning wounds.';
    }
    return 'Caused by a pathogenic organism. Connect to internet for detailed Gemini AI diagnosis.';
  }

  String _getOfflineTreatment(String raw) {
    final l = raw.toLowerCase();
    if (l.contains('healthy'))   { return 'No treatment needed. Maintain current care practices.'; }
    if (l.contains('blight'))    { return '1) Apply Mancozeb 75% WP @ 2.5 g/liter OR Cymoxanil+Mancozeb. 2) Remove infected parts. 3) Copper Oxychloride 50% WP @ 3 g/liter (organic). 4) Repeat every 7–10 days.'; }
    if (l.contains('rust'))      { return '1) Apply Propiconazole 25% EC @ 1 ml/liter OR Tebuconazole. 2) Sulfur 80% WP @ 3 g/liter (organic). 3) Remove infected leaves. 4) Repeat at 14-day intervals.'; }
    if (l.contains('bacterial')) { return '1) Copper Oxychloride 50% WP @ 3 g/liter. 2) Streptomycin+Copper for severe cases. 3) Remove infected material. 4) Avoid overhead irrigation.'; }
    if (l.contains('mildew'))    { return '1) Carbendazim 50% WP @ 1 g/liter OR Sulfur 80% WP @ 3 g/liter. 2) Neem oil 5 ml/liter (organic). 3) Improve air circulation.'; }
    if (l.contains('mosaic') || l.contains('virus') || l.contains('curl')) {
      return '1) No cure — remove and destroy infected plants. 2) Control vectors with Imidacloprid 17.8% SL @ 0.5 ml/liter. 3) Use reflective mulches.';
    }
    return '1) Remove infected plant parts. 2) Apply appropriate fungicide/bactericide. 3) Improve crop sanitation. 4) Connect to internet for Gemini AI recommendations.';
  }

  String _getOfflinePrevention(String raw) {
    final l = raw.toLowerCase();
    if (l.contains('healthy')) { return 'Continue good practices: proper spacing, balanced fertilisation, regular monitoring.'; }
    if (l.contains('virus') || l.contains('mosaic') || l.contains('curl')) {
      return '1) Use certified virus-free/resistant varieties. 2) Control insect vectors. 3) Remove infected plants immediately (roguing). 4) Crop rotation.';
    }
    return '1) Use certified disease-free seeds. 2) Crop rotation (3-year cycle). 3) Proper plant spacing for air circulation. 4) Avoid overhead irrigation. 5) Destroy infected debris after harvest.';
  }

  DiseaseModel _fallbackDetection(String imageUrl, String userId, String error) {
    String msg = 'AI analysis unavailable. ';
    final e = error.toLowerCase();
    if (e.contains('api key')) {
      msg += 'API key not configured.';
    } else if (e.contains('timeout') || e.contains('timed')) {
      msg += 'Request timed out. Check internet.';
    } else if (e.contains('429') || e.contains('quota') || e.contains('rate')) {
      msg += 'Rate limit reached. Try again later.';
    } else {
      msg += 'Check your internet connection.';
    }

    return DiseaseModel(
      id         : const Uuid().v4(),
      name       : 'Analysis Unavailable',
      confidence : 0.0,
      cause      : msg,
      treatment  : 'Please retry when internet is available, or consult a local agricultural expert.',
      prevention : 'Ensure good lighting and take a close-up photo of the affected plant part.',
      imageUrl   : imageUrl,
      userId     : userId,
      source     : 'error',
    );
  }
}
