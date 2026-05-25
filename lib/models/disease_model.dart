/// Disease detection result model
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class DiseaseModel {
  final String id;
  final String name;
  final double confidence;
  final String cause;
  final String treatment;
  final String prevention;
  final String imageUrl;
  final DateTime detectedAt;
  final String userId;
  final String? plantName;
  final String? plantInfo;
  /// Detection engine: 'gemini' | 'offline' | 'error'
  final String source;

  DiseaseModel({
    required this.id,
    required this.name,
    required this.confidence,
    required this.cause,
    required this.treatment,
    required this.prevention,
    required this.imageUrl,
    required this.userId,
    this.plantName,
    this.plantInfo,
    this.source = 'gemini',
    DateTime? detectedAt,
  }) : detectedAt = detectedAt ?? DateTime.now();

  factory DiseaseModel.fromMap(Map<String, dynamic> map) {
    return DiseaseModel(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Unknown',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      cause: map['cause'] ?? '',
      treatment: map['treatment'] ?? '',
      prevention: map['prevention'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      userId: map['userId'] ?? '',
      plantName: map['plantName'],
      plantInfo: map['plantInfo'],
      detectedAt: (map['detectedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      source: map['source'] as String? ?? 'gemini',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'confidence': confidence,
      'cause': cause,
      'treatment': treatment,
      'prevention': prevention,
      'imageUrl': imageUrl,
      'userId': userId,
      'plantName': plantName,
      'plantInfo': plantInfo,
      'source': source,
      'detectedAt': Timestamp.fromDate(detectedAt),
    };
  }

  /// Sample disease data for demonstration
  static List<DiseaseModel> getSampleDiseases() {
    return [
      DiseaseModel(
        id: '1',
        name: 'Leaf Blight',
        confidence: 0.0,
        cause: 'Caused by fungal pathogens (Alternaria, Helminthosporium). Spreads in warm, humid conditions.',
        treatment:
            'Apply Mancozeb (0.25%) or Copper Oxychloride spray. Remove and destroy infected leaves.',
        prevention:
            'Use resistant varieties. Maintain proper spacing. Avoid excessive nitrogen fertilization. Practice crop rotation.',
        imageUrl: '',
        userId: '',
      ),
      DiseaseModel(
        id: '2',
        name: 'Powdery Mildew',
        confidence: 0.0,
        cause: 'Caused by Erysiphe cichoracearum fungus. Thrives in dry and warm conditions with high humidity.',
        treatment:
            'Spray Sulphur (0.3%) or Karathane (0.05%). Apply neem oil for organic treatment.',
        prevention:
            'Ensure good air circulation. Avoid overcrowding plants. Water at the base instead of overhead.',
        imageUrl: '',
        userId: '',
      ),
      DiseaseModel(
        id: '3',
        name: 'Bacterial Wilt',
        confidence: 0.0,
        cause: 'Caused by Ralstonia solanacearum bacteria. Spreads through contaminated soil and water.',
        treatment:
            'No chemical cure. Remove and destroy infected plants. Apply Trichoderma to soil.',
        prevention:
            'Use disease-free seeds. Practice crop rotation with non-host crops. Improve soil drainage.',
        imageUrl: '',
        userId: '',
      ),
      DiseaseModel(
        id: '4',
        name: 'Late Blight',
        confidence: 0.0,
        cause: 'Caused by Phytophthora infestans. Favored by cool, moist weather conditions.',
        treatment:
            'Apply Metalaxyl + Mancozeb (Ridomil Gold). Spray Chlorothalonil preventively.',
        prevention:
            'Plant resistant varieties. Maintain good drainage. Remove volunteer plants and crop debris.',
        imageUrl: '',
        userId: '',
      ),
      DiseaseModel(
        id: '5',
        name: 'Healthy',
        confidence: 0.0,
        cause: 'No disease detected. The plant appears healthy.',
        treatment: 'No treatment needed. Continue regular care and monitoring.',
        prevention:
            'Maintain proper nutrition, watering, and sunlight. Regular monitoring for early detection.',
        imageUrl: '',
        userId: '',
      ),
    ];
  }
}
