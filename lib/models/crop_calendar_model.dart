/// Crop Calendar Model — user's personalized crop schedule stored in Firestore
library;

import 'package:cloud_firestore/cloud_firestore.dart';

/// A single step/task in the crop calendar
class CalendarStep {
  final String title;
  final String description;
  final String stage; // e.g. "Land Preparation", "Sowing", "Vegetative", etc.
  final int dayFrom; // days from sowing start
  final int dayTo;
  final bool isCompleted;
  final String? completedDate;

  CalendarStep({
    required this.title,
    required this.description,
    required this.stage,
    required this.dayFrom,
    required this.dayTo,
    this.isCompleted = false,
    this.completedDate,
  });

  factory CalendarStep.fromMap(Map<String, dynamic> map) {
    return CalendarStep(
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      stage: map['stage'] ?? '',
      dayFrom: map['dayFrom'] ?? 0,
      dayTo: map['dayTo'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
      completedDate: map['completedDate'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'stage': stage,
      'dayFrom': dayFrom,
      'dayTo': dayTo,
      'isCompleted': isCompleted,
      'completedDate': completedDate,
    };
  }

  CalendarStep copyWith({bool? isCompleted, String? completedDate}) {
    return CalendarStep(
      title: title,
      description: description,
      stage: stage,
      dayFrom: dayFrom,
      dayTo: dayTo,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate ?? this.completedDate,
    );
  }
}

/// User's crop calendar schedule
class CropCalendar {
  final String id;
  final String userId;
  final String cropName;
  final String marathiName;
  final String sowingDate; // yyyy-MM-dd
  final String season; // Kharif, Rabi, Zaid
  final String soilType;
  final String region;
  final String irrigationType; // Drip, Flood, Sprinkler, Rainfed
  final double landArea; // in acres
  final String landUnit; // acres, hectares, guntha
  final List<CalendarStep> steps;
  final String aiSummary; // AI-generated summary
  final DateTime createdAt;
  final DateTime updatedAt;
  final String status; // active, completed, archived

  CropCalendar({
    required this.id,
    required this.userId,
    required this.cropName,
    this.marathiName = '',
    required this.sowingDate,
    required this.season,
    this.soilType = '',
    this.region = '',
    this.irrigationType = 'Rainfed',
    this.landArea = 1.0,
    this.landUnit = 'acres',
    this.steps = const [],
    this.aiSummary = '',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.status = 'active',
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory CropCalendar.fromMap(Map<String, dynamic> map, String docId) {
    return CropCalendar(
      id: docId,
      userId: map['userId'] ?? '',
      cropName: map['cropName'] ?? '',
      marathiName: map['marathiName'] ?? '',
      sowingDate: map['sowingDate'] ?? '',
      season: map['season'] ?? '',
      soilType: map['soilType'] ?? '',
      region: map['region'] ?? '',
      irrigationType: map['irrigationType'] ?? 'Rainfed',
      landArea: (map['landArea'] ?? 1.0).toDouble(),
      landUnit: map['landUnit'] ?? 'acres',
      steps: (map['steps'] as List<dynamic>?)
              ?.map((s) => CalendarStep.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
      aiSummary: map['aiSummary'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'cropName': cropName,
      'marathiName': marathiName,
      'sowingDate': sowingDate,
      'season': season,
      'soilType': soilType,
      'region': region,
      'irrigationType': irrigationType,
      'landArea': landArea,
      'landUnit': landUnit,
      'steps': steps.map((s) => s.toMap()).toList(),
      'aiSummary': aiSummary,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
      'status': status,
    };
  }

  /// Progress percentage
  double get progress {
    if (steps.isEmpty) return 0;
    final done = steps.where((s) => s.isCompleted).length;
    return done / steps.length;
  }

  /// Current stage name
  String get currentStage {
    final pending = steps.where((s) => !s.isCompleted).toList();
    if (pending.isEmpty) return 'Completed ✅';
    return pending.first.stage;
  }

  /// Next pending step
  CalendarStep? get nextStep {
    final pending = steps.where((s) => !s.isCompleted).toList();
    return pending.isEmpty ? null : pending.first;
  }

  /// Completed steps count
  int get completedSteps => steps.where((s) => s.isCompleted).length;
}
