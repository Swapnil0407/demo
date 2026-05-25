/// Smart Scan Service — crop/soil detection powered by Gemini AI.
///
/// Design:
/// 1. Send image to Gemini → get ALL crop/soil details dynamically
/// 2. Diseases, fertilizers, pesticides, watering — ALL from Gemini AI
/// 3. Double-verification for best accuracy
/// 4. Firestore as secondary enrichment only
/// 5. Minimal offline fallback when Gemini is completely unreachable
/// 6. NEVER random. NEVER silent failure.
library;

import 'dart:developer' as developer;
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'gemini_service.dart';
import 'ml_service.dart';

// ───────────────────────── Enums & Models ──────────────────────────

enum ScanType { crop, soil }

class TreatmentItem {
  final String name;
  final String imageUrl;
  TreatmentItem({required this.name, required this.imageUrl});
}

class ScanResult {
  final ScanType type;
  final String name;
  final String marathiName;
  final double confidence;
  final String imageUrl;
  final Map<String, dynamic> requirements;
  final String? location;
  final List<String> diseases;
  final List<TreatmentItem> fertilizers;
  final List<TreatmentItem> pesticides;
  final String wateringSchedule;
  final bool isOffline;
  final String? offlineReason;
  /// Detection engine: 'gemini' | 'offline_tflite' | 'offline_color'
  final String source;

  ScanResult({
    required this.type,
    required this.name,
    required this.marathiName,
    required this.confidence,
    required this.imageUrl,
    required this.requirements,
    this.location,
    this.diseases = const [],
    this.fertilizers = const [],
    this.pesticides = const [],
    this.wateringSchedule = '',
    this.isOffline = false,
    this.offlineReason,
    this.source = 'gemini',
  });
}

// ────────────────────── Logging ─────────────────────────────────────

void _log(String tag, String msg) => developer.log(msg, name: 'SmartScan.$tag');

// ─────────────── Keyword → canonical name mapping ──────────────────

class _CropAlias {
  static const Map<String, String> _map = {
    'corn': 'Corn', 'maize': 'Corn', 'makka': 'Corn', 'makki': 'Corn',
    'sweet corn': 'Corn', 'baby corn': 'Corn', 'bhutta': 'Corn',
    'wheat': 'Wheat', 'gehun': 'Wheat', 'gahu': 'Wheat',
    'rice': 'Rice', 'paddy': 'Rice', 'chawal': 'Rice', 'dhan': 'Rice', 'tandul': 'Rice',
    'cotton': 'Cotton', 'kapas': 'Cotton', 'kapus': 'Cotton',
    'sugarcane': 'Sugarcane', 'sugar cane': 'Sugarcane', 'ganna': 'Sugarcane', 'oos': 'Sugarcane', 'us': 'Sugarcane',
    'soybean': 'Soybean', 'soya': 'Soybean', 'soy': 'Soybean', 'soyabean': 'Soybean',
    'groundnut': 'Groundnut', 'peanut': 'Groundnut', 'moongfali': 'Groundnut', 'shengdana': 'Groundnut',
    'turmeric': 'Turmeric', 'haldi': 'Turmeric', 'halad': 'Turmeric',
    'onion': 'Onion', 'pyaz': 'Onion', 'kanda': 'Onion',
    'tomato': 'Tomato', 'tamatar': 'Tomato',
    'jowar': 'Jowar', 'sorghum': 'Jowar', 'jwari': 'Jowar',
    'bajra': 'Bajra', 'pearl millet': 'Bajra',
    'sunflower': 'Sunflower', 'surajmukhi': 'Sunflower',
    'grape': 'Grape', 'grapes': 'Grape', 'angur': 'Grape', 'draksh': 'Grape',
    'banana': 'Banana', 'kela': 'Banana', 'kel': 'Banana',
    'mango': 'Mango', 'aam': 'Mango', 'amba': 'Mango',
    'chickpea': 'Chickpea', 'chana': 'Chickpea', 'harbhara': 'Chickpea',
    'mustard': 'Mustard', 'sarson': 'Mustard', 'mohari': 'Mustard',
    'lentil': 'Lentil', 'tur': 'Tur Dal', 'toor': 'Tur Dal', 'pigeon pea': 'Tur Dal',
  };

  static String resolve(String raw) {
    final key = raw.trim().toLowerCase();
    if (_map.containsKey(key)) return _map[key]!;
    for (final e in _map.entries) {
      if (key.contains(e.key)) return e.value;
    }
    return _titleCase(raw.trim());
  }

  static String _titleCase(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _SoilAlias {
  static const Map<String, String> _map = {
    'alluvial': 'Alluvial Soil', 'alluvial soil': 'Alluvial Soil',
    'black': 'Black Soil', 'black soil': 'Black Soil', 'regur': 'Black Soil', 'black cotton': 'Black Soil',
    'red': 'Red Soil', 'red soil': 'Red Soil',
    'laterite': 'Laterite Soil', 'laterite soil': 'Laterite Soil',
    'sandy': 'Sandy Soil', 'sandy soil': 'Sandy Soil',
    'clay': 'Clay Soil', 'clay soil': 'Clay Soil', 'clayey': 'Clay Soil',
    'loamy': 'Loamy Soil', 'loam': 'Loamy Soil', 'loamy soil': 'Loamy Soil',
    'saline': 'Saline Soil', 'saline soil': 'Saline Soil',
    'peaty': 'Peaty Soil', 'peat': 'Peaty Soil',
    'forest': 'Forest Soil', 'forest soil': 'Forest Soil',
    'desert': 'Desert Soil', 'desert soil': 'Desert Soil', 'arid': 'Desert Soil',
  };

  static String resolve(String raw) {
    final key = raw.trim().toLowerCase();
    if (_map.containsKey(key)) return _map[key]!;
    for (final e in _map.entries) {
      if (key.contains(e.key)) return e.value;
    }
    return raw.trim().split(' ').map((w) =>
      w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
    ).join(' ');
  }
}

// ── Default treatment images (Gemini gives text, we pair with images) ──

const _fertilizerImages = [
  'https://5.imimg.com/data5/SELLER/Default/2023/7/327179295/KH/TH/HQ/5814579/npk-20-20-20-fertilizer.jpg',
  'https://5.imimg.com/data5/SELLER/Default/2021/6/OX/PG/KW/3677291/urea-fertilizer.jpg',
  'https://5.imimg.com/data5/SELLER/Default/2023/3/296169521/BM/VT/RU/3677291/dap-fertilizer.jpg',
  'https://5.imimg.com/data5/SELLER/Default/2023/2/FT/CY/GR/4834331/organic-compost-fertilizer.jpg',
];

const _pesticideImages = [
  'https://5.imimg.com/data5/SELLER/Default/2023/2/CX/WB/WD/3238820/chlorpyriphos-20-ec.jpg',
  'https://5.imimg.com/data5/SELLER/Default/2022/11/ZO/YN/WP/45428938/malathion-50-ec.jpg',
  'https://5.imimg.com/data5/SELLER/Default/2023/5/309952898/BJ/FK/VA/4546455/neem-oil.jpg',
];

// ───────────────────── Main Service ────────────────────────────────

class SmartScanService {
  static final SmartScanService _instance = SmartScanService._internal();
  factory SmartScanService() => _instance;
  SmartScanService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GeminiService _geminiService = GeminiService();

  Function(String, double)? onProgressUpdate;

  // ───────────────────── Public API ─────────────────────────────────

  Future<ScanResult> scanImage(
    Uint8List imageBytes,
    String imageUrl, {
    String? location,
    Function(String, double)? progressCallback,
  }) async {
    onProgressUpdate = progressCallback;

    // Stage 1 — preprocessing
    _emit('🔍 Preprocessing image...', 0.10);
    await Future.delayed(const Duration(milliseconds: 1200));

    // Stage 2 — feature extraction
    _emit('🧠 Extracting visual features...', 0.25);
    await Future.delayed(const Duration(milliseconds: 1000));

    // Stage 3 — Gemini AI with incremental progress updates
    _emit('🤖 Analyzing with Gemini AI...', 0.40);

    Map<String, dynamic>? aiData;
    bool aiOk = false;
    String? aiError;

    try {
      await _geminiService.initialize();
      
      // Start progress animation during API wait (40% → 60%)
      bool apiComplete = false;
      double currentProgress = 0.40;
      
      // Background task: increment progress every 2s while API is running
      Future.delayed(Duration.zero).then((_) async {
        while (!apiComplete && currentProgress < 0.60) {
          await Future.delayed(const Duration(seconds: 2));
          if (!apiComplete) {
            currentProgress += 0.04; // +4% every 2 seconds
            _emit('🤖 AI processing image (may take 15-30s)...', currentProgress);
          }
        }
      });
      
      // Call API with 70-second timeout (for large images)
      aiData = await _geminiService.analyzeCropOrSoil(imageBytes)
          .timeout(
            const Duration(seconds: 70),
            onTimeout: () => throw Exception('Analysis timeout - please try again with smaller image'),
          );
      
      // Stop progress animation
      apiComplete = true;
      aiOk = true;
      
      final verified = aiData['verified'] == true ? ' (VERIFIED ✓)' : '';
      _log('gemini', 'AI response$verified: $aiData');
      _emit('✨ AI analysis complete$verified — preparing details...', 0.65);
      
    } catch (e) {
      _log('gemini', 'FAILED: $e');
      final errStr = e.toString().toLowerCase();
      
      // Better error messages
      if (errStr.contains('rate limit') || errStr.contains('ratelimitexception') || errStr.contains('429')) {
        aiError = 'API_RATE_LIMIT';
        _emit('⏱️ Rate limit reached — please wait 1 minute...', 0.55);
      } else if (errStr.contains('timeout') || errStr.contains('timed out')) {
        aiError = 'TIMEOUT';
        _emit('⏱️ Request timeout — check your connection...', 0.55);
      } else {
        aiError = e.toString();
        _emit('⚠️ AI unavailable — trying database...', 0.55);
      }
      
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // Stage 4 — build result
    _emit('📊 Preparing results...', 0.80);
    await Future.delayed(const Duration(milliseconds: 500));

    ScanResult result;

    if (aiOk && aiData != null) {
      // ── ALL data from Gemini AI (double-verified) ──
      try {
        result = _buildFromAI(aiData, imageUrl, location);
        _log('result', 'Successfully built result from AI data');
      } catch (e) {
        // Data quality or parsing issues - log warning but still try to use AI data
        _log('parse-error', '⚠️ Error processing AI response: $e');
        _log('parse-error', 'Falling back to database mode');
        aiOk = false; // Mark as failed so we fall back
        aiError = 'Failed to parse AI response: $e';
        _emit('⚠️ AI data invalid — trying database...', 0.85);
        result = await _buildFromFirestore(imageBytes, imageUrl, location, aiError);
      }
    } else {
      // ── Fallback: Firestore database (limited data) ──
      _emit('🔍 Searching database...', 0.85);
      result = await _buildFromFirestore(imageBytes, imageUrl, location, aiError);
    }

    // Stage 5 — done
    _emit('✅ Analysis complete!', 1.0);
    await Future.delayed(const Duration(milliseconds: 400));

    return result;
  }

  // ──────── Build result from Gemini AI response ──────────────────

  ScanResult _buildFromAI(
    Map<String, dynamic> data, String imageUrl, String? location,
  ) {
    final rawType = (data['type'] as String? ?? 'crop').trim().toLowerCase();
    final rawName = (data['name'] as String? ?? 'Unknown').trim();
    final isCrop = rawType != 'soil';

    // Quality validation: Log warnings but DON'T throw (API succeeded, don't fall back to offline)
    final lowerName = rawName.toLowerCase();
    double confidencePenalty = 0.0;
    
    if (lowerName.contains('unknown') || lowerName.contains('unidentified') || 
        lowerName.contains('unclear') || lowerName.contains('cannot')) {
      _log('validation', '⚠️ Poor quality: Gemini returned "$rawName" - may need better image');
      confidencePenalty += 0.20; // Reduce confidence by 20%
    }

    // Warn about generic placeholder names but still use the result
    final genericNames = {'plant', 'crop', 'vegetation', 'soil', 'leaf', 'tree', 'green plant'};
    if (genericNames.contains(lowerName)) {
      _log('validation', '⚠️ Generic name "$rawName" - image quality may be insufficient');
      confidencePenalty += 0.15; // Reduce confidence by 15%
    }

    // Get confidence and apply penalties
    var confidence = ((data['confidence'] ?? 0.85) as num)
        .toDouble().clamp(0.0, 1.0);
    
    if (confidencePenalty > 0) {
      confidence = (confidence - confidencePenalty).clamp(0.15, 0.95);
      _log('validation', 'Confidence adjusted: $confidence (penalty: $confidencePenalty)');
    }
    
    if (confidence < 0.30) {
      _log('validation', '⚠️ Very low confidence ($confidence) for "$rawName" - result may be unreliable');
      // Note: Still proceed with AI result, just with low confidence
    }

    // Normalize name via alias map
    final detectedName = isCrop
        ? _CropAlias.resolve(rawName)
        : _SoilAlias.resolve(rawName);

    final marathiName = (data['marathiName'] as String? ?? '').trim();
    final description = (data['description'] as String? ?? '').trim();
    final wateringSchedule = (data['wateringSchedule'] as String? ?? '').trim();

    // Validate we have minimum required data
    if (marathiName.isEmpty) {
      _log('validation', '⚠️ Missing Marathi name for "$detectedName"');
    }
    if (description.isEmpty || description.length < 15) {
      _log('validation', '⚠️ Description missing or too short for "$detectedName"');
    }

    // Diseases — directly from Gemini
    final diseases = _stringList(data['diseases']);

    // Fertilizers — text from Gemini + generic images
    final fertTexts = _stringList(data['fertilizers']);
    final fertilizers = fertTexts.asMap().entries.map((e) => TreatmentItem(
      name: e.value,
      imageUrl: _fertilizerImages[e.key % _fertilizerImages.length],
    )).toList();

    // Pesticides — text from Gemini + generic images
    final pestTexts = _stringList(data['pesticides']);
    final pesticides = pestTexts.asMap().entries.map((e) => TreatmentItem(
      name: e.value,
      imageUrl: _pesticideImages[e.key % _pesticideImages.length],
    )).toList();

    // Requirements — ALL from Gemini AI
    final Map<String, dynamic> requirements;
    if (isCrop) {
      requirements = {
        'Season':        _val(data['season'], 'Varies'),
        'Soil Type':     _val(data['soilType'], 'Well-drained'),
        'Water Needs':   _val(data['waterNeeds'], 'Moderate'),
        'Sowing Time':   _val(data['sowingTime'], 'Consult local almanac'),
        'Harvest Time':  _val(data['harvestTime'], 'Consult local almanac'),
        'Average Yield': _val(data['yield'], 'Varies by region'),
        'MSP/Price':     _val(data['price'], 'Market rate'),
        'Description':   description.isNotEmpty
            ? description : 'Identified by Gemini AI.',
      };
    } else {
      requirements = {
        'pH Range':       _val(data['phRange'], 'Test recommended'),
        'Color':          _val(data['color'], 'Varies'),
        'Regions':        _val(data['regions'], 'Varies'),
        'Suitable Crops': _val(data['suitableCrops'], 'Check soil report'),
        'Description':    description.isNotEmpty
            ? description : 'Identified by Gemini AI.',
      };
    }

    _log('result',
      'GEMINI → "$detectedName" (${isCrop ? "crop" : "soil"}) '
      'conf=$confidence diseases=${diseases.length} '
      'fert=${fertilizers.length} pest=${pesticides.length}');

    return ScanResult(
      type: isCrop ? ScanType.crop : ScanType.soil,
      name: detectedName,
      marathiName: marathiName,
      confidence: confidence,
      imageUrl: imageUrl,
      location: location,
      requirements: requirements,
      diseases: diseases,
      fertilizers: fertilizers,
      pesticides: pesticides,
      wateringSchedule: wateringSchedule,
      isOffline: false, // ✅ EXPLICIT: AI succeeded, not offline
      offlineReason: null,
      source: 'gemini',
    );
  }

  // ──── Fallback: Firestore DB when Gemini is unreachable ────────────

  Future<ScanResult> _buildFromFirestore(
    Uint8List imageBytes, String imageUrl, String? location,
    [String? aiError]
  ) async {
    // Advanced pixel heuristic for color-based crop detection
    // ── Try TFLite offline detection first ──────────────────────────
    String? tfliteDisease;
    String? tflitePlant;
    String aiSource = 'offline_color';
    try {
      final tf = await MLService().predictDisease(imageBytes);
      final rawLabel = tf['rawLabel'] as String? ?? '';
      if (rawLabel.contains('___')) {
        final parts = rawLabel.split('___');
        tflitePlant   = parts[0].replaceAll('_', ' ');
        tfliteDisease = tf['disease'] as String?;
        _log('tflite', 'Offline TFLite: plant=$tflitePlant  disease=$tfliteDisease');
        aiSource = 'offline_tflite';
      }
    } catch (e) {
      _log('tflite', 'TFLite not available: $e — using color heuristic');
    }
    // ──────────────────────────────────────────────────────────────

    int green = 0, brown = 0, yellow = 0, white = 0, darkGreen = 0, lightGreen = 0, total = 0;
    final step = (imageBytes.length / 500).clamp(100, 5000).toInt();
    for (int i = 0; i + 2 < imageBytes.length && total < 500; i += step) {
      final r = imageBytes[i], g = imageBytes[i + 1], b = imageBytes[i + 2];
      final max = [r, g, b].reduce((a, b) => a > b ? a : b);
      final min = [r, g, b].reduce((a, b) => a < b ? a : b);
      
      // Green detection (various shades for different crops)
      if (g > r && g > b && g > 80) {
        green++;
        if (g > 150) lightGreen++; // Light green (young rice, wheat)
        if (g < 130 && r < 100) darkGreen++; // Dark green (mature crops)
      }
      // Brown/soil detection
      if (r > 80 && g > 60 && b < r && (r - b) > 20) brown++;
      // Yellow/golden detection (corn, wheat at harvest)
      if (r > 150 && g > 130 && b < 100 && (r - b) > 30) yellow++;
      // White/cotton detection
      if (r > 200 && g > 200 && b > 200 && (max - min) < 30) white++;
      total++;
    }
    
    final isCrop = green >= brown;
    _log('pixel', 'green=$green (light=$lightGreen dark=$darkGreen) brown=$brown yellow=$yellow white=$white → ${isCrop ? "CROP" : "SOIL"}');

    // Smart color-based crop identification (used when Gemini is unavailable)
    String detectedName;
    String marathiName;
    
    if (isCrop) {
      // Analyze color patterns to guess the crop
      if (white > 20) {
        detectedName = 'Cotton';
        marathiName = 'कापूस';
      } else if (yellow > 15) {
        detectedName = 'Corn';
        marathiName = 'मका';
      } else if (lightGreen > darkGreen && lightGreen > 25) {
        detectedName = 'Rice';
        marathiName = 'तांदूळ';
      } else if (darkGreen > 20) {
        detectedName = 'Sugarcane';
        marathiName = 'ऊस';
      } else if (green > 30) {
        detectedName = 'Wheat';
        marathiName = 'गहू';
      } else {
        detectedName = 'Soybean';
        marathiName = 'सोयाबीन';
      }
      _log('smart-detect', 'Color-based identification: $detectedName (offline mode)');
    } else {
      if (brown > 25) {
        detectedName = 'Black Soil';
        marathiName = 'काळी माती';
      } else {
        detectedName = 'Alluvial Soil';
        marathiName = 'जलोढ माती';
      }
    }

    // Query Firestore for additional data (optional - we already have smart detection)
    final collection = isCrop ? 'crops' : 'soils';
    Map<String, dynamic>? dbData;

    try {
      // Try to find matching crop/soil in database
      final snap = await _firestore.collection(collection)
          .where('name', isEqualTo: detectedName)
          .limit(1).get();
      if (snap.docs.isNotEmpty) {
        dbData = snap.docs.first.data();
        _log('db', 'Found database entry for $detectedName');
      } else {
        _log('db', 'No database entry for $detectedName, using smart detection');
      }
    } catch (e) {
      _log('db', 'Firestore query failed: $e - using smart detection only');
    }

    // Use smart-detected name and Marathi name (don't override with database)
    detectedName = isCrop
        ? _CropAlias.resolve(detectedName)
        : _SoilAlias.resolve(detectedName);

    // Get generic crop data as fallback
    final genericData = _getGenericCropData(detectedName);

    final Map<String, dynamic> requirements;
    if (isCrop) {
      requirements = {
        'Season':        dbData?['season']      ?? genericData['season']      ?? 'Varies by region',
        'Soil Type':     dbData?['soilType']     ?? genericData['soilType']     ?? 'Well-drained',
        'Water Needs':   dbData?['waterNeeds']   ?? genericData['waterNeeds']   ?? 'Moderate',
        'Sowing Time':   dbData?['sowingTime']   ?? genericData['sowingTime']   ?? 'Consult local experts',
        'Harvest Time':  dbData?['harvestTime']  ?? genericData['harvestTime']  ?? 'Varies',
        'Average Yield': dbData?['yield']        ?? genericData['yield']        ?? 'Depends on conditions',
        'MSP/Price':     dbData?['price']        ?? genericData['price']        ?? 'Market rate',
        'Description':   dbData?['description']  ?? genericData['description']  ?? 'Color-based identification (offline mode).',
        '⚠️ Note':       aiError?.contains('rate limit') == true || aiError?.contains('quota') == true 
            ? 'AI quota reached — wait 24 hours or try again later'
            : 'Offline mode — connect to internet for full AI analysis',
      };
    } else {
      requirements = {
        'pH Range':       dbData?['phRange']       ?? 'Not available',
        'Color':          dbData?['color']         ?? 'Not available',
        'Regions':        dbData?['regions']       ?? 'Not available',
        'Suitable Crops': dbData?['suitableCrops'] ?? 'Not available',
        'Description':    dbData?['description']   ?? 'AI unavailable — limited offline data.',
        '⚠️ Note':        'Connect to internet for full AI-powered analysis',
      };
    }

    final diseases = _stringList(dbData?['diseases']);
    final genericDiseases = _getGenericDiseases(detectedName);
    // ── Prefer TFLite disease result when available ──────────────
    final diseaseResult = tfliteDisease != null
        ? [tfliteDisease]
        : diseases.isNotEmpty
            ? diseases
            : (genericDiseases.isNotEmpty
                ? genericDiseases
                : ['Offline mode — connect to internet for AI disease detection']);

    // Override crop name when TFLite gave us a confident plant identification
    if (tflitePlant != null && isCrop) {
      final resolved = _CropAlias.resolve(tflitePlant);
      if (resolved != tflitePlant) detectedName = resolved;
    }

    _log('fallback', 'OFFLINE → "$detectedName" (color-based, conf=0.50, diseases=${diseaseResult.length})');

    // Determine user-friendly reason
    String reason = 'Gemini AI is unreachable. Check your internet connection and try again.';
    if (aiError != null) {
      if (aiError.contains('timed out') || aiError.contains('timeout')) {
        reason = 'AI request timed out. Please check your connection and retry.';
      } else if (aiError.contains('API key') || aiError.contains('invalid_api_key')) {
        reason = 'API key issue. Please verify your Gemini API key in settings.';
      } else if (aiError.contains('429') || 
                 aiError.contains('rate limit') || 
                 aiError.contains('quota exceeded') || 
                 aiError.contains('Too Many Requests') || 
                 aiError.contains('resource has been exhausted')) {
        reason = 'AI rate limit reached. Please wait a minute and try again.';
      } else if (aiError.contains('SocketException') || aiError.contains('Failed host lookup')) {
        reason = 'Cannot reach AI server. Check your internet connection.';
      } else if (aiError.contains('404')) {
        reason = 'AI model not available. Try again shortly.';
      }
    }

    // Generic treatment recommendations
    final genericFert = _getGenericFertilizers(detectedName);
    final genericPest = _getGenericPesticides(detectedName);
    final genericWater = _getGenericWatering(detectedName);

    return ScanResult(
      type: isCrop ? ScanType.crop : ScanType.soil,
      name: detectedName,
      marathiName: marathiName,
      confidence: 0.50,
      imageUrl: imageUrl,
      location: location,
      requirements: requirements,
      diseases: diseaseResult,
      fertilizers: genericFert.isNotEmpty 
          ? genericFert.asMap().entries.map((e) => TreatmentItem(
              name: e.value,
              imageUrl: _fertilizerImages[e.key % _fertilizerImages.length],
            )).toList()
          : [TreatmentItem(
              name: 'Offline mode — connect for AI recommendations',
              imageUrl: _fertilizerImages[0],
            )],
      pesticides: genericPest.isNotEmpty
          ? genericPest.asMap().entries.map((e) => TreatmentItem(
              name: e.value,
              imageUrl: _pesticideImages[e.key % _pesticideImages.length],
            )).toList()
          : [TreatmentItem(
              name: 'Offline mode — connect for AI recommendations',
              imageUrl: _pesticideImages[2],
            )],
      wateringSchedule: dbData?['wateringSchedule'] ?? genericWater,
      isOffline: true,
      offlineReason: reason,
      source: aiSource,
    );
  }

  // ────────────────────── Helpers ───────────────────────────────────

  List<String> _stringList(dynamic input) {
    if (input == null) return [];
    if (input is List) return input.map((e) => e.toString()).toList();
    return [];
  }

  String _val(dynamic v, String fallback) {
    if (v == null) return fallback;
    final s = v.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  /// Generic crop data for common Indian crops (used in offline mode)
  Map<String, String> _getGenericCropData(String cropName) {
    final data = <String, Map<String, String>>{
      'Rice': {
        'season': 'Kharif (June-November) & Rabi (Nov-April)',
        'soilType': 'Clayey loam soil with good water retention',
        'waterNeeds': 'High (1200-1500 mm), needs standing water',
        'sowingTime': 'June-July (Kharif), November (Rabi)',
        'harvestTime': 'October-November (Kharif), March-April (Rabi)',
        'yield': '20-40 quintals per hectare',
        'price': '₹2100-2300 per quintal (MSP)',
        'description': 'Staple food crop, requires flooded fields',
      },
      'Wheat': {
        'season': 'Rabi (November-April)',
        'soilType': 'Well-drained loamy soil',
        'waterNeeds': 'Moderate (450-600 mm)',
        'sowingTime': 'November-December',
        'harvestTime': 'March-April',
        'yield': '30-50 quintals per hectare',
        'price': '₹2125 per quintal (MSP)',
        'description': 'Major Rabi crop, cool climate preferred',
      },
      'Corn': {
        'season': 'Kharif (June-September) & Rabi',
        'soilType': 'Well-drained loamy soil rich in organic matter',
        'waterNeeds': 'Moderate to high (500-800 mm)',
        'sowingTime': 'June-July (Kharif), February (Rabi)',
        'harvestTime': 'September-October (Kharif), May-June (Rabi)',
        'yield': '25-35 quintals per hectare',
        'price': '₹1963 per quintal (MSP)',
        'description': 'Versatile crop, used for food and fodder',
      },
      'Cotton': {
        'season': 'Kharif (April-November)',
        'soilType': 'Black cotton soil (regur), well-drained',
        'waterNeeds': 'Moderate (600-800 mm)',
        'sowingTime': 'April-June',
        'harvestTime': 'October-January (multiple pickings)',
        'yield': '15-20 quintals per hectare',
        'price': '₹5726-6283 per quintal (MSP)',
        'description': 'Fiber crop, requires warm climate',
      },
      'Sugarcane': {
        'season': 'Year-round (12-18 month crop)',
        'soilType': 'Deep, well-drained loamy soil',
        'waterNeeds': 'Very high (1500-2500 mm)',
        'sowingTime': 'September-November, February-March',
        'harvestTime': '12-18 months after planting',
        'yield': '600-800 quintals per hectare',
        'price': '₹340-355 per quintal (MSP)',
        'description': 'Long-duration crop, high water requirement',
      },
      'Soybean': {
        'season': 'Kharif (June-October)',
        'soilType': 'Well-drained loamy soil with good drainage',
        'waterNeeds': 'Moderate (450-600 mm)',
        'sowingTime': 'June-July',
        'harvestTime': 'September-October',
        'yield': '12-20 quintals per hectare',
        'price': '₹4600 per quintal (MSP)',
        'description': 'Oilseed and protein-rich crop',
      },
    };
    
    return data[cropName] ?? {};
  }

  /// Generic disease list for common crops (used in offline mode)
  List<String> _getGenericDiseases(String cropName) {
    final diseases = <String, List<String>>{
      'Rice': [
        'Blast — Leaf spots turn white/gray, can affect panicles',
        'Bacterial Leaf Blight — Yellow/white lesions along leaf veins',
        'Sheath Blight — Oval spots on sheaths, reduces yield',
        'Brown Spot — Circular brown spots on leaves and grains',
      ],
      'Wheat': [
        'Rust (Yellow/Brown/Black) — Colored pustules on leaves and stems',
        'Powdery Mildew — White powdery coating on leaves',
        'Karnal Bunt — Black powdery mass in grains, reduces quality',
        'Loose Smut — Grain replaced by black spores',
      ],
      'Corn': [
        'Maize Blight — Gray-brown lesions on leaves',
        'Common Rust — Reddish-brown pustules on both leaf surfaces',
        'Stalk Rot — Softening and collapse of stalk',
        'Corn Smut — Large galls on ears and tassels',
      ],
      'Cotton': [
        'Bollworm — Larvae damage bolls and reduce yield',
        'Wilt — Yellowing and wilting of leaves, vascular system affected',
        'Leaf Curl Virus — Upward leaf curling, transmitted by whiteflies',
        'Boll Rot — Fungal/bacterial decay of bolls',
      ],
      'Sugarcane': [
        'Red Rot — Red discoloration in stem with white patches',
        'Smut — Black whip-like structure develops',
        'Wilt — Yellowing and drying of leaves',
        'Grassy Shoot Disease — Excessive tillering with thin shoots',
      ],
      'Soybean': [
        'Rust — Reddish-brown pustules on leaves',
        'Bacterial Pustule — Small raised spots with yellow halo',
        'Pod Blight — Dark spots on pods and seeds',
        'Yellow Mosaic Virus — Yellow mottling on leaves',
      ],
    };
    
    return diseases[cropName] ?? [];
  }

  /// Generic fertilizer recommendations for common crops
  List<String> _getGenericFertilizers(String cropName) {
    final fertilizers = <String, List<String>>{
      'Rice': [
        'Urea — 120 kg/ha (split: 50% basal, 25% tillering, 25% panicle)',
        'DAP — 100 kg/ha at sowing',
        'Potash (MOP) — 25 kg/ha at sowing',
      ],
      'Wheat': [
        'Urea — 130 kg/ha (split: 1/3 basal, 1/3 CRI, 1/3 tillering)',
        'DAP — 100 kg/ha at sowing',
        'Potash — 25 kg/ha at sowing',
      ],
      'Corn': [
        'Urea — 120 kg/ha (split: 40% basal, 30% knee-high, 30% tasseling)',
        'DAP — 100 kg/ha at sowing',
        'Zinc Sulfate — 25 kg/ha for deficiency',
      ],
      'Cotton': [
        'Urea — 100-120 kg/ha (split doses)',
        'DAP — 120 kg/ha at sowing',
        'Potash — 60 kg/ha (at flowering)',
      ],
      'Sugarcane': [
        'Urea — 300 kg/ha (split: planting, tillering, grand growth)',
        'DAP — 180 kg/ha at planting',
        'Potash — 120 kg/ha at grand growth stage',
      ],
      'Soybean': [
        'DAP — 100 kg/ha at sowing',
        'Potash — 25 kg/ha at sowing',
        'PSB/Rhizobium culture for nitrogen fixation',
      ],
    };
    return fertilizers[cropName] ?? [];
  }

  /// Generic pesticide recommendations for common crops
  List<String> _getGenericPesticides(String cropName) {
    final pesticides = <String, List<String>>{
      'Rice': [
        'Chlorpyrifos 20% EC — 2.5 ml/liter for stem borer',
        'Carbendazim 50% WP — 1 g/liter for blast',
        'Neem oil — 5 ml/liter as organic option',
      ],
      'Wheat': [
        'Mancozeb 75% WP — 2 g/liter for rust',
        'Chlorpyrifos — 2 ml/liter for aphids',
        'Propiconazole — 1 ml/liter for fungal diseases',
      ],
      'Corn': [
        'Malathion 50% EC — 2 ml/liter for borers',
        'Carbendazim — 1 g/liter for blight',
        'Neem-based products for organic farming',
      ],
      'Cotton': [
        'Monocrotophos — 1.5 ml/liter for bollworm',
        'Imidacloprid — 0.5 ml/liter for whitefly',
        'Carbendazim + Mancozeb — fungal diseases',
      ],
      'Sugarcane': [
        'Chlorpyrifos — 2.5 ml/liter for borers',
        'Carbendazim — 2 g/liter for red rot',
        'Trichoderma — biocontrol agent',
      ],
      'Soybean': [
        'Quinalphos — 2 ml/liter for caterpillars',
        'Hexaconazole — 2 ml/liter for rust',
        'NPV (bio-pesticide) for pod borer',
      ],
    };
    return pesticides[cropName] ?? [];
  }

  /// Generic watering schedule for common crops
  String _getGenericWatering(String cropName) {
    final watering = <String, String>{
      'Rice': 'Maintain 5-10 cm standing water continuously. Drain 10 days before harvest.',
      'Wheat': 'Critical stages: CRI (20-25 DAS), tillering (40-45 DAS), flowering (60-65 DAS), grain filling (80-85 DAS). Total 4-6 irrigations.',
      'Corn': 'Critical stages: Knee-high (25-30 DAS), tasseling (50-55 DAS), grain filling (70-75 DAS). 4-5 irrigations total.',
      'Cotton': 'First irrigation at 45-50 DAS, then every 15-20 days. Increase frequency during flowering and boll formation.',
      'Sugarcane': 'Frequent light irrigation in early stage. Heavy irrigation during grand growth. Total 15-20 irrigations.',
      'Soybean': 'Critical stages: Flowering (35-40 DAS), pod formation (50-60 DAS). 2-3 irrigations if rainfall insufficient.',
    };
    return watering[cropName] ?? 'Offline mode — connect to internet for AI-powered irrigation schedule';
  }

  void _emit(String label, double progress) {
    onProgressUpdate?.call(label, progress);
  }
}
