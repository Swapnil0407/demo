/// Backend API Service - Calls Firebase Functions proxy for Gemini AI
/// This bypasses CORS restrictions in web browsers
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import '../utils/constants.dart';

void _log(String tag, String msg) => developer.log(msg, name: 'BackendAPI.$tag');

class BackendApiService {
  static final BackendApiService _instance = BackendApiService._internal();
  factory BackendApiService() => _instance;
  BackendApiService._internal();

  // Firebase Functions URL - Backend proxy for Gemini AI
  static const String _baseUrl = 'https://analyzeimage-oxdj6rhjya-uc.a.run.app';
  
  // Rate limiting
  DateTime? _lastRequestTime;
  static const _minRequestInterval = Duration(seconds: 1); // 1s between requests
  int _consecutiveFailures = 0;
  static const _maxRetries = 3;
  
  // Response caching (1 hour)
  final Map<String, _CachedResponse> _cache = {};
  static const _cacheExpiry = Duration(hours: 1);
  
  /// Generate cache key from image and prompt
  String _getCacheKey(Uint8List imageBytes, String prompt) {
    final imageHash = sha256.convert(imageBytes.take(1000).toList()).toString();
    final promptHash = sha256.convert(utf8.encode(prompt)).toString();
    return '$imageHash:$promptHash';
  }
  
  /// Check if cached response is still valid
  Map<String, dynamic>? _getCached(String key) {
    final cached = _cache[key];
    if (cached == null) return null;
    
    if (DateTime.now().difference(cached.timestamp) > _cacheExpiry) {
      _cache.remove(key);
      return null;
    }
    
    _log('cache', 'Cache HIT! Saved an API call 🎯');
    return cached.data;
  }
  
  // Example: https://us-central1-agridose-123.cloudfunctions.net
  // Or local emulator: http://127.0.0.1:5001/agridose-123/us-central1

  /// Analyze image with Gemini AI via backend proxy (with retry logic)
  Future<Map<String, dynamic>> analyzeImage({
    required Uint8List imageBytes,
    required String prompt,
    String? model,
    bool useCache = true,
  }) async {
    // Use single source of truth for model
    model ??= AppConstants.geminiModel;
    // Check cache first
    if (useCache) {
      final cacheKey = _getCacheKey(imageBytes, prompt);
      final cached = _getCached(cacheKey);
      if (cached != null) return cached;
      
      _log('cache', 'Cache MISS - calling API');
    }
    
    // Throttle requests to avoid hitting rate limits
    await _throttleRequest();
    
    _log('analyze', 'Calling backend API: ${imageBytes.length} bytes, prompt length: ${prompt.length}');

    // Retry logic with exponential backoff
    Exception? lastException;
    
    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      try {
        final result = await _performAnalysis(imageBytes, prompt, model, attempt);
        _consecutiveFailures = 0; // Reset on success
        
        // Cache successful response
        if (useCache) {
          final cacheKey = _getCacheKey(imageBytes, prompt);
          _cache[cacheKey] = _CachedResponse(result, DateTime.now());
          _log('cache', 'Cached response (${_cache.length} total)');
        }
        
        return result;
      } on RateLimitException catch (e) {
        lastException = e;
        if (attempt < _maxRetries) {
          final waitTime = e.retryAfter ?? Duration(seconds: 5 * attempt);
          _log('retry', 'Rate limited. Waiting ${waitTime.inSeconds}s before retry $attempt/$_maxRetries');
          await Future.delayed(waitTime);
          continue;
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (attempt < _maxRetries) {
          _log('retry', 'Request failed, retry $attempt/$_maxRetries: $e');
          await Future.delayed(Duration(seconds: attempt)); // Faster: 1s, 2s, 3s
          continue;
        }
      }
    }
    
    _consecutiveFailures++;
    throw lastException ?? Exception('All retry attempts failed');
  }
  
  /// Throttle requests to prevent hitting rate limits
  Future<void> _throttleRequest() async {
    if (_lastRequestTime != null) {
      final elapsed = DateTime.now().difference(_lastRequestTime!);
      if (elapsed < _minRequestInterval) {
        final wait = _minRequestInterval - elapsed;
        _log('throttle', 'Waiting ${wait.inMilliseconds}ms to avoid rate limit');
        await Future.delayed(wait);
      }
    }
    _lastRequestTime = DateTime.now();
  }
  
  /// Compress image to reduce upload time (max 800px, 75% quality for faster processing)
  Uint8List _compressImage(Uint8List imageBytes) {
    try {
      final originalSize = imageBytes.length;
      _log('compress', 'Original image: ${(originalSize / 1024).toStringAsFixed(1)} KB');
      
      // Decode image
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        _log('compress', 'Failed to decode, using original');
        return imageBytes;
      }
      
      // Resize if too large (max width: 800px for faster processing)
      img.Image resized = image;
      if (image.width > 800) {
        resized = img.copyResize(image, width: 800);
        _log('compress', 'Resized from ${image.width}x${image.height} to ${resized.width}x${resized.height}');
      }
      
      // Compress to JPEG with 75% quality (good balance between quality and speed)
      final compressed = img.encodeJpg(resized, quality: 75);
      final compressedSize = compressed.length;
      final reduction = ((1 - compressedSize / originalSize) * 100).toStringAsFixed(1);
      _log('compress', 'Compressed: ${(compressedSize / 1024).toStringAsFixed(1)} KB ($reduction% smaller)');
      
      return Uint8List.fromList(compressed);
    } catch (e) {
      _log('compress', 'Compression failed: $e, using original');
      return imageBytes;
    }
  }
  
  /// Perform the actual analysis request
  Future<Map<String, dynamic>> _performAnalysis(
    Uint8List imageBytes, 
    String prompt, 
    String model,
    int attemptNumber,
  ) async {
    try {
      // Compress image before encoding for faster upload
      final processedBytes = _compressImage(imageBytes);
      final base64Image = base64Encode(processedBytes);
      _log('analyze', 'Image encoded to base64: ${base64Image.length} chars');

      // Call Firebase Function
      _log('analyze', 'Calling: $_baseUrl/analyzeImage');
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'imageBase64': base64Image,
          'prompt': prompt,
          'model': model,
        }),
      ).timeout(const Duration(seconds: 45)); // Reduced timeout

      _log('analyze', 'Backend responded: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _log('analyze', 'Backend response parsed, success: ${data['success']}');
        _log('analyze', 'Processing time: ${data['processingTime']}ms');
        
        // Parse the result (JSON string from Gemini)
        final resultText = data['result'] as String;
        _log('analyze', 'Result text length: ${resultText.length}, preview: ${resultText.substring(0, resultText.length > 200 ? 200 : resultText.length)}');
        final parsed = _parseJsonResponse(resultText);
        _log('analyze', 'Parsed result: ${parsed.keys.join(", ")}');
        return parsed;
      } else if (response.statusCode == 429) {
        // Rate limit - extract retry time if available
        _log('error', 'Rate limit (429): ${response.body}');
        try {
          final error = jsonDecode(response.body);
          final retryAfter = error['retryAfter'] != null 
            ? Duration(seconds: error['retryAfter'] as int)
            : const Duration(seconds: 60);
          throw RateLimitException('Gemini API rate limit exceeded', retryAfter);
        } catch (e) {
          if (e is RateLimitException) rethrow;
          throw RateLimitException('Rate limit exceeded', const Duration(seconds: 60));
        }
      } else if (response.statusCode == 504) {
        // Gateway timeout
        _log('error', 'Gateway timeout (504): ${response.body}');
        throw Exception('Backend timeout - image may be too large. Try a smaller photo.');
      } else {
        _log('error', 'Backend error ${response.statusCode}: ${response.body}');
        try {
          final error = jsonDecode(response.body);
          final errorMsg = error['error'] ?? 'Backend API error ${response.statusCode}';
          _log('error', 'Error message: $errorMsg');
          throw Exception(errorMsg);
        } catch (e) {
          if (e is! Exception) {
            throw Exception('Backend API error ${response.statusCode}: ${response.body}');
          }
          rethrow;
        }
      }
    } on RateLimitException {
      rethrow;
    } catch (e) {
      _log('error', '=== Backend API Exception ===');
      _log('error', 'Type: ${e.runtimeType}');
      _log('error', 'Message: $e');
      _log('error', 'Stack: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Generate text with Gemini AI via backend proxy
  Future<String> generateText({
    required String prompt,
    String? model,
  }) async {
    // Use single source of truth for model
    model ??= AppConstants.geminiModel;
    _log('generate', 'Calling backend API for text generation');

    try {
      final response = await http.post(
        Uri.parse('https://generatetext-oxdj6rhjya-uc.a.run.app'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'prompt': prompt,
          'model': model,
        }),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result'] as String;
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please wait a moment.');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Backend API error');
      }
    } catch (e) {
      _log('error', 'Text generation failed: $e');
      rethrow;
    }
  }

  /// Parse JSON response from Gemini (handles markdown code blocks)
  Map<String, dynamic> _parseJsonResponse(String raw) {
    _log('parse', 'Parsing response, length: ${raw.length}');
    var text = raw.trim();
    
    // Remove markdown code fences
    if (text.startsWith('```json')) text = text.substring(7);
    if (text.startsWith('```')) text = text.substring(3);
    if (text.endsWith('```')) text = text.substring(0, text.length - 3);
    text = text.trim();

    // Find JSON object
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    
    if (start == -1 || end == -1) {
      _log('parse-error', 'No JSON found in text: $text');
      throw Exception('Invalid JSON response from backend: no braces found');
    }

    text = text.substring(start, end + 1);
    _log('parse', 'Extracted JSON: ${text.substring(0, text.length > 300 ? 300 : text.length)}...');
    
    try {
      final result = jsonDecode(text) as Map<String, dynamic>;
      _log('parse', 'Successfully parsed, keys: ${result.keys.join(", ")}');
      return result;
    } catch (e) {
      _log('parse-error', 'JSON decode failed: $e, text was: $text');
      throw Exception('Failed to parse backend response: $e');
    }
  }

  /// Health check - verify backend is accessible
  Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('https://health-oxdj6rhjya-uc.a.run.app'),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final healthy = data['status'] == 'healthy';
        _log('health', 'Backend health: $healthy, Gemini configured: ${data['geminiConfigured']}');
        return healthy;
      }
      return false;
    }catch (e) {
      _log('health', 'Health check failed: $e');
      return false;
    }
  }
  
  /// Get current API usage status
  int get consecutiveFailures => _consecutiveFailures;
  
  /// Check if we're likely rate limited
  bool get isLikelyRateLimited => _consecutiveFailures >= 2;
}

/// Custom exception for rate limiting
class RateLimitException implements Exception {
  final String message;
  final Duration? retryAfter;
  
  RateLimitException(this.message, [this.retryAfter]);
  
  @override
  String toString() => 'RateLimitException: $message${retryAfter != null ? " (retry after ${retryAfter!.inSeconds}s)" : ""}';
}

/// Cached response with timestamp
class _CachedResponse {
  final Map<String, dynamic> data;
  final DateTime timestamp;
  
  _CachedResponse(this.data, this.timestamp);
}
