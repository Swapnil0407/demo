/// Scan history model for image gallery
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class ScanHistoryModel {
  final String id;
  final String imageUrl;
  final String diseaseName;
  final double confidence;
  final DateTime scannedAt;
  final String userId;

  ScanHistoryModel({
    required this.id,
    required this.imageUrl,
    required this.diseaseName,
    required this.confidence,
    required this.userId,
    DateTime? scannedAt,
  }) : scannedAt = scannedAt ?? DateTime.now();

  factory ScanHistoryModel.fromMap(Map<String, dynamic> map) {
    return ScanHistoryModel(
      id: map['id'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      diseaseName: map['diseaseName'] ?? '',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      userId: map['userId'] ?? '',
      scannedAt: (map['scannedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'diseaseName': diseaseName,
      'confidence': confidence,
      'userId': userId,
      'scannedAt': Timestamp.fromDate(scannedAt),
    };
  }
}
