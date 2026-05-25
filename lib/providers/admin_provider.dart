/// Admin state provider for managing app content (Crops, Equipment, etc.)
library;

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// A generic item stored in Firestore by admin
class AdminItem {
  final String id;
  final String collection;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime updatedAt;

  AdminItem({
    required this.id,
    required this.collection,
    required this.data,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get name => data['name'] ?? '';
  String get marathiName => data['marathiName'] ?? '';
  String get description => data['description'] ?? '';
  String get imageUrl => data['imageUrl'] ?? '';

  factory AdminItem.fromDoc(DocumentSnapshot doc, String collection) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return AdminItem(
      id: doc.id,
      collection: collection,
      data: map,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ...data,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }
}

/// Defines a manageable collection with its field schema
class AdminCategory {
  final String name;
  final String marathiName;
  final String collectionName;
  final IconData icon;
  final Color color;
  final List<AdminField> fields;

  const AdminCategory({
    required this.name,
    required this.marathiName,
    required this.collectionName,
    required this.icon,
    required this.color,
    required this.fields,
  });
}

class AdminField {
  final String key;
  final String label;
  final String hint;
  final bool required;
  final bool multiline;
  final FieldType type;

  const AdminField({
    required this.key,
    required this.label,
    this.hint = '',
    this.required = false,
    this.multiline = false,
    this.type = FieldType.text,
  });
}

enum FieldType { text, number, multiline, tags }

/// All admin-manageable categories
final List<AdminCategory> adminCategories = [
  AdminCategory(
    name: 'Crops',
    marathiName: 'पिके',
    collectionName: 'crops',
    icon: Icons.eco_rounded,
    color: Colors.green,
    fields: [
      const AdminField(key: 'name', label: 'Crop Name', hint: 'e.g. Rice', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', hint: 'e.g. तांदूळ / भात', required: true),
      const AdminField(key: 'season', label: 'Season', hint: 'Kharif / Rabi / Zaid'),
      const AdminField(key: 'description', label: 'Description', hint: 'Crop details...', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', hint: 'मराठी वर्णन...', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'soilType', label: 'Soil Type', hint: 'e.g. Alluvial, Black'),
      const AdminField(key: 'waterNeeds', label: 'Water Needs', hint: 'e.g. High, Medium'),
      const AdminField(key: 'sowingTime', label: 'Sowing Time', hint: 'e.g. June-July'),
      const AdminField(key: 'harvestTime', label: 'Harvest Time', hint: 'e.g. Nov-Dec'),
      const AdminField(key: 'yield', label: 'Avg Yield', hint: 'e.g. 25-30 quintal/acre'),
      const AdminField(key: 'price', label: 'MSP / Price', hint: 'e.g. ₹2,183/quintal'),
    ],
  ),
  AdminCategory(
    name: 'Soil Types',
    marathiName: 'मातीचे प्रकार',
    collectionName: 'soils',
    icon: Icons.terrain_rounded,
    color: Colors.brown,
    fields: [
      const AdminField(key: 'name', label: 'Soil Name', hint: 'e.g. Alluvial Soil', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', hint: 'e.g. गाळाची माती', required: true),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'phRange', label: 'pH Range', hint: 'e.g. 6.0-8.5'),
      const AdminField(key: 'color', label: 'Color', hint: 'e.g. Light grey to ash'),
      const AdminField(key: 'regions', label: 'Regions', hint: 'e.g. Indo-Gangetic plains'),
    ],
  ),
  AdminCategory(
    name: 'Equipment',
    marathiName: 'शेती उपकरणे',
    collectionName: 'equipment',
    icon: Icons.agriculture_rounded,
    color: Colors.blueGrey,
    fields: [
      const AdminField(key: 'name', label: 'Equipment Name', hint: 'e.g. Tractor', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', hint: 'e.g. ट्रॅक्टर', required: true),
      const AdminField(key: 'category', label: 'Category', hint: 'e.g. Primary, Tillage, Sowing'),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'priceRange', label: 'Price Range', hint: 'e.g. ₹3-12 Lakh'),
      const AdminField(key: 'powerSource', label: 'Power Source', hint: 'e.g. Diesel Engine'),
      const AdminField(key: 'subsidy', label: 'Subsidy Info', hint: 'e.g. 20-50% under PM scheme'),
    ],
  ),
  AdminCategory(
    name: 'Irrigation',
    marathiName: 'सिंचन',
    collectionName: 'irrigation',
    icon: Icons.water_drop_rounded,
    color: Colors.cyan,
    fields: [
      const AdminField(key: 'name', label: 'Method Name', hint: 'e.g. Drip Irrigation', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', hint: 'e.g. ठिबक सिंचन', required: true),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'efficiency', label: 'Efficiency', hint: 'e.g. 90-95%'),
      const AdminField(key: 'costRange', label: 'Cost Range', hint: 'e.g. ₹15K-80K/acre'),
      const AdminField(key: 'subsidy', label: 'Subsidy Info', hint: 'e.g. PMKSY: 55%'),
    ],
  ),
  AdminCategory(
    name: 'Pesticides',
    marathiName: 'कीटकनाशके',
    collectionName: 'pesticides',
    icon: Icons.pest_control_rounded,
    color: Colors.red,
    fields: [
      const AdminField(key: 'name', label: 'Pesticide Name', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', required: true),
      const AdminField(key: 'type', label: 'Type', hint: 'Chemical / Organic / Bio'),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'target', label: 'Target Pests', hint: 'e.g. Aphids, Bollworm'),
      const AdminField(key: 'dose', label: 'Dosage', hint: 'e.g. 0.5 ml/L'),
      const AdminField(key: 'price', label: 'Price', hint: 'e.g. ₹250-400/100ml'),
    ],
  ),
  AdminCategory(
    name: 'Fertilizers',
    marathiName: 'खते',
    collectionName: 'fertilizers',
    icon: Icons.science_rounded,
    color: Colors.teal,
    fields: [
      const AdminField(key: 'name', label: 'Fertilizer Name', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', required: true),
      const AdminField(key: 'type', label: 'Type', hint: 'Chemical / Organic / Micro'),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'npk', label: 'NPK Ratio', hint: 'e.g. 46-0-0'),
      const AdminField(key: 'dose', label: 'Dosage', hint: 'e.g. 50-100 kg/acre'),
      const AdminField(key: 'price', label: 'Price', hint: 'e.g. ₹266/45 kg bag'),
    ],
  ),
  AdminCategory(
    name: 'Organic Farming',
    marathiName: 'सेंद्रिय शेती',
    collectionName: 'organic',
    icon: Icons.grass_rounded,
    color: Colors.lightGreen,
    fields: [
      const AdminField(key: 'name', label: 'Method Name', required: true),
      const AdminField(key: 'marathiName', label: 'Marathi Name', required: true),
      const AdminField(key: 'description', label: 'Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'marathiDescription', label: 'Marathi Description', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'imageUrl', label: 'Image URL', hint: 'https://...'),
      const AdminField(key: 'benefits', label: 'Benefits', multiline: true, type: FieldType.multiline),
      const AdminField(key: 'steps', label: 'Steps / Process', multiline: true, type: FieldType.multiline),
    ],
  ),
];

class AdminProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<AdminItem> _items = [];
  bool _isLoading = false;
  String? _error;

  List<AdminItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch all items in a collection
  Future<void> fetchItems(String collection) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection(collection)
          .orderBy('updatedAt', descending: true)
          .get();
      _items = snapshot.docs
          .map((doc) => AdminItem.fromDoc(doc, collection))
          .toList();
    } catch (e) {
      // If index not ready, fetch without ordering
      try {
        final snapshot = await _db.collection(collection).get();
        _items = snapshot.docs
            .map((doc) => AdminItem.fromDoc(doc, collection))
            .toList();
      } catch (e2) {
        _error = e2.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new item
  Future<bool> addItem(String collection, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      data['createdAt'] = Timestamp.now();
      data['updatedAt'] = Timestamp.now();
      await _db.collection(collection).add(data);
      await fetchItems(collection);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update an existing item
  Future<bool> updateItem(
      String collection, String docId, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      data['updatedAt'] = Timestamp.now();
      await _db.collection(collection).doc(docId).update(data);
      await fetchItems(collection);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete an item
  Future<bool> deleteItem(String collection, String docId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _db.collection(collection).doc(docId).delete();
      _items.removeWhere((item) => item.id == docId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get item count for a collection
  Future<int> getItemCount(String collection) async {
    try {
      final snapshot = await _db.collection(collection).count().get();
      return snapshot.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
