/// Crop Calendar Service — uses Gemini AI to generate personalized
/// step-by-step crop schedules based on user's crop, soil, region, and season.
/// All schedule data comes from Gemini AI backend, not static data.
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/crop_calendar_model.dart';
import '../utils/constants.dart';

void _log(String tag, String msg) =>
    developer.log(msg, name: 'CalendarSvc.$tag');

class CropCalendarService {
  static final CropCalendarService _instance = CropCalendarService._internal();
  factory CropCalendarService() => _instance;
  CropCalendarService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const _collection = 'crop_calendars';

  // ────────────────── Gemini AI Schedule Generator ─────────────────

  /// Generate a complete step-by-step crop calendar using Gemini AI.
  /// Returns a list of [CalendarStep] plus an AI summary and Marathi name.
  Future<Map<String, dynamic>> generateSchedule({
    required String cropName,
    required String sowingDate,
    required String season,
    String soilType = '',
    String region = '',
    String irrigationType = 'Rainfed',
    double landArea = 1.0,
    String landUnit = 'acres',
  }) async {
    final key = AppConstants.geminiApiKey;
    if (key.isEmpty || key == 'YOUR_GEMINI_API_KEY') {
      throw Exception('Gemini API key not configured');
    }

    final model = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: key,
      generationConfig: GenerationConfig(
        temperature: 0.3,
        topK: 20,
        topP: 0.9,
        maxOutputTokens: 4096,
      ),
    );

    final prompt = '''
You are an expert Indian agricultural scientist. Generate a COMPLETE step-by-step growing calendar for a farmer.

Farmer's Details:
- Crop: $cropName
- Sowing/Planting Date: $sowingDate
- Season: $season
${soilType.isNotEmpty ? '- Soil Type: $soilType' : ''}
${region.isNotEmpty ? '- Region: $region' : ''}
- Irrigation: $irrigationType
- Land Area: $landArea $landUnit

Generate a detailed calendar with ALL stages from land preparation until harvest and post-harvest.
Each step should have specific timing (days from sowing), practical instructions, and dosages.

IMPORTANT:
- Use REAL agricultural science data
- Include specific fertilizer names, dosages (kg/acre), and timing
- Include pest/disease watch at each stage
- Include irrigation schedule for each stage
- Include Marathi name for the crop
- Cover the ENTIRE crop lifecycle
- Give at least 15-25 steps covering all stages

Respond ONLY with this JSON (no markdown, no explanation):
{
  "marathiName": "Crop name in Marathi script",
  "summary": "Brief 2-3 line overview of the complete crop cycle for this farmer",
  "steps": [
    {
      "title": "Step title (short, action-oriented)",
      "description": "Detailed instructions with dosages, methods, timing. 2-4 sentences.",
      "stage": "Stage name (one of: Land Preparation, Seed Treatment, Sowing, Germination, Vegetative Growth, Tillering, Flowering, Fruiting, Grain Filling, Maturity, Harvesting, Post-Harvest, Storage)",
      "dayFrom": 0,
      "dayTo": 7
    }
  ]
}

Make dayFrom/dayTo relative to the sowing date (day 0 = sowing day).
Land preparation steps should have negative dayFrom values (e.g., -30 to -1).
''';

    _log('gemini', 'Generating schedule for "$cropName" sown $sowingDate');

    try {
      final response = await model.generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 45),
              onTimeout: () => throw Exception('Gemini API timed out after 45s'));
      final raw = response.text ?? '';
      _log('gemini', 'Raw response length: ${raw.length}');

      if (raw.trim().isEmpty) {
        throw Exception('Empty response from Gemini');
      }

      return _parseScheduleResponse(raw);
    } catch (e) {
      _log('gemini', 'Failed: $e');

      // Try fallback models in order
      for (final fallbackName in ['gemini-2.5-flash', 'gemini-2.0-flash', 'gemini-2.0-flash-lite']) {
        try {
          final fallbackModel = GenerativeModel(
            model: fallbackName,
            apiKey: key,
            generationConfig: GenerationConfig(
              temperature: 0.3,
              maxOutputTokens: 4096,
            ),
          );
          final response =
              await fallbackModel.generateContent([Content.text(prompt)])
                  .timeout(const Duration(seconds: 45));
          final raw = response.text ?? '';
          if (raw.trim().isNotEmpty) {
            return _parseScheduleResponse(raw);
          }
        } catch (fallbackErr) {
          _log('gemini', 'Fallback "$fallbackName" failed: $fallbackErr');
        }
      }

      rethrow;
    }
  }

  Map<String, dynamic> _parseScheduleResponse(String raw) {
    var text = raw.trim();
    if (text.startsWith('```json')) text = text.substring(7);
    if (text.startsWith('```')) text = text.substring(3);
    if (text.endsWith('```')) text = text.substring(0, text.length - 3);
    text = text.trim();

    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) {
      throw Exception('No JSON found in Gemini response');
    }

    final jsonStr = text.substring(start, end + 1);
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;

    final marathiName = data['marathiName'] as String? ?? '';
    final summary = data['summary'] as String? ?? '';
    final stepsRaw = data['steps'] as List<dynamic>? ?? [];

    final steps = stepsRaw.map((s) {
      final map = s as Map<String, dynamic>;
      return CalendarStep(
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        stage: map['stage'] ?? 'General',
        dayFrom: (map['dayFrom'] ?? 0) is int
            ? map['dayFrom']
            : (map['dayFrom'] as num).toInt(),
        dayTo: (map['dayTo'] ?? 0) is int
            ? map['dayTo']
            : (map['dayTo'] as num).toInt(),
      );
    }).toList();

    // Sort by dayFrom
    steps.sort((a, b) => a.dayFrom.compareTo(b.dayFrom));

    _log('parse', 'Parsed ${steps.length} steps, marathiName="$marathiName"');

    return {
      'marathiName': marathiName,
      'summary': summary,
      'steps': steps,
    };
  }

  // ────────────────── Firestore CRUD ───────────────────────────────

  /// Save a new crop calendar to Firestore
  Future<String> saveCalendar(CropCalendar calendar) async {
    final doc = await _firestore.collection(_collection).add(calendar.toMap());
    _log('db', 'Saved calendar ${doc.id} for "${calendar.cropName}"');
    return doc.id;
  }

  /// Get all calendars for a user
  Future<List<CropCalendar>> getUserCalendars(String userId) async {
    try {
      final snap = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snap.docs
          .map((d) => CropCalendar.fromMap(d.data(), d.id))
          .toList();
    } catch (e) {
      _log('db', 'Error loading calendars: $e');
      return [];
    }
  }

  /// Get a single calendar by ID
  Future<CropCalendar?> getCalendar(String calendarId) async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(calendarId).get();
      if (!doc.exists) return null;
      return CropCalendar.fromMap(doc.data()!, doc.id);
    } catch (e) {
      _log('db', 'Error loading calendar: $e');
      return null;
    }
  }

  /// Update step completion status
  Future<void> updateStepStatus(
    String calendarId,
    int stepIndex,
    bool isCompleted,
  ) async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(calendarId).get();
      if (!doc.exists) return;

      final calendar = CropCalendar.fromMap(doc.data()!, doc.id);
      final updatedSteps = List<CalendarStep>.from(calendar.steps);

      if (stepIndex < updatedSteps.length) {
        updatedSteps[stepIndex] = updatedSteps[stepIndex].copyWith(
          isCompleted: isCompleted,
          completedDate:
              isCompleted ? DateTime.now().toIso8601String() : null,
        );
      }

      await _firestore.collection(_collection).doc(calendarId).update({
        'steps': updatedSteps.map((s) => s.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      _log('db', 'Updated step $stepIndex → $isCompleted');
    } catch (e) {
      _log('db', 'Error updating step: $e');
    }
  }

  /// Delete a calendar
  Future<void> deleteCalendar(String calendarId) async {
    await _firestore.collection(_collection).doc(calendarId).delete();
    _log('db', 'Deleted calendar $calendarId');
  }

  /// Update calendar status
  Future<void> updateStatus(String calendarId, String status) async {
    await _firestore.collection(_collection).doc(calendarId).update({
      'status': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
