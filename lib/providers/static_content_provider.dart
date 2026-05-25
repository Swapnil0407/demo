/// Provider for managing static content that can be edited by admin
/// Stores overrides in Firestore 'app_content' collection
library;

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single editable content card
class ContentCard {
  final String id;
  final String section; // e.g. 'msp_kharif', 'mandi', 'market_tips', 'farming_tips'
  final Map<String, dynamic> data;
  final int sortOrder;
  final bool isActive;

  ContentCard({
    required this.id,
    required this.section,
    required this.data,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory ContentCard.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return ContentCard(
      id: doc.id,
      section: map['_section'] ?? '',
      data: Map<String, dynamic>.from(map)..remove('_section')..remove('_sortOrder')..remove('_isActive')..remove('_updatedAt')..remove('_createdAt'),
      sortOrder: map['_sortOrder'] ?? 0,
      isActive: map['_isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ...data,
      '_section': section,
      '_sortOrder': sortOrder,
      '_isActive': isActive,
      '_updatedAt': Timestamp.now(),
    };
  }

  String get name => data['name'] ?? data['title'] ?? '';
  String get marathiName => data['marathi'] ?? data['marathiName'] ?? '';
}

/// Defines a section of static content that can be edited
class ContentSection {
  final String id;
  final String name;
  final String marathiName;
  final IconData icon;
  final Color color;
  final String description;
  final List<ContentFieldDef> fields;
  final List<Map<String, dynamic>> defaults;

  const ContentSection({
    required this.id,
    required this.name,
    required this.marathiName,
    required this.icon,
    required this.color,
    required this.description,
    required this.fields,
    required this.defaults,
  });
}

class ContentFieldDef {
  final String key;
  final String label;
  final String hint;
  final bool required;
  final bool multiline;

  const ContentFieldDef({
    required this.key,
    required this.label,
    this.hint = '',
    this.required = false,
    this.multiline = false,
  });
}

/// All editable static content sections
final List<ContentSection> contentSections = [
  ContentSection(
    id: 'msp_kharif',
    name: 'MSP Kharif Prices',
    marathiName: 'खरीप MSP दर',
    icon: Icons.currency_rupee_rounded,
    color: Colors.green,
    description: 'Minimum Support Prices for Kharif season crops',
    fields: [
      const ContentFieldDef(key: 'name', label: 'Crop Name', hint: 'e.g. Paddy (Common)', required: true),
      const ContentFieldDef(key: 'marathi', label: 'Marathi Name', hint: 'e.g. भात (सामान्य)', required: true),
      const ContentFieldDef(key: 'variety', label: 'Variety', hint: 'e.g. Common'),
      const ContentFieldDef(key: 'msp', label: 'MSP (₹/quintal)', hint: 'e.g. 2300', required: true),
      const ContentFieldDef(key: 'change', label: 'Change from last year', hint: 'e.g. ↑ ₹117 from last year'),
    ],
    defaults: [],
  ),
  ContentSection(
    id: 'msp_rabi',
    name: 'MSP Rabi Prices',
    marathiName: 'रब्बी MSP दर',
    icon: Icons.currency_rupee_rounded,
    color: Colors.brown,
    description: 'Minimum Support Prices for Rabi season crops',
    fields: [
      const ContentFieldDef(key: 'name', label: 'Crop Name', hint: 'e.g. Wheat', required: true),
      const ContentFieldDef(key: 'marathi', label: 'Marathi Name', hint: 'e.g. गहू', required: true),
      const ContentFieldDef(key: 'variety', label: 'Variety', hint: 'e.g. All'),
      const ContentFieldDef(key: 'msp', label: 'MSP (₹/quintal)', hint: 'e.g. 2275', required: true),
      const ContentFieldDef(key: 'change', label: 'Change from last year', hint: 'e.g. ↑ ₹150'),
    ],
    defaults: [],
  ),
  ContentSection(
    id: 'mandi',
    name: 'APMC Mandis',
    marathiName: 'APMC मंडी माहिती',
    icon: Icons.store_rounded,
    color: Colors.blue,
    description: 'APMC Mandi details and contacts',
    fields: [
      const ContentFieldDef(key: 'name', label: 'Mandi Name', hint: 'e.g. Vashi APMC', required: true),
      const ContentFieldDef(key: 'marathi', label: 'Marathi Name', hint: 'e.g. वाशी', required: true),
      const ContentFieldDef(key: 'location', label: 'Location', hint: 'e.g. Navi Mumbai, Maharashtra'),
      const ContentFieldDef(key: 'crops', label: 'Major Crops', hint: 'e.g. Onion, Potato, Tomato'),
      const ContentFieldDef(key: 'contact', label: 'Contact', hint: 'e.g. Market helpline: 1800-233-4455'),
      const ContentFieldDef(key: 'special', label: 'Special Info', hint: 'Any special note'),
    ],
    defaults: [],
  ),
  ContentSection(
    id: 'market_tips',
    name: 'Market Tips',
    marathiName: 'बाजार टिप्स',
    icon: Icons.tips_and_updates_rounded,
    color: Colors.orange,
    description: 'Marketing tips for farmers',
    fields: [
      const ContentFieldDef(key: 'title', label: 'Title', hint: 'e.g. 📊 Check eNAM before selling', required: true),
      const ContentFieldDef(key: 'desc', label: 'Description (English)', hint: 'Detailed tip...', multiline: true),
      const ContentFieldDef(key: 'marathi', label: 'Description (Marathi)', hint: 'मराठीत माहिती...', multiline: true),
    ],
    defaults: [],
  ),
  ContentSection(
    id: 'farming_tips',
    name: 'Farming Tips',
    marathiName: 'शेती टिप्स',
    icon: Icons.lightbulb_rounded,
    color: Colors.amber,
    description: 'General farming tips shown on dashboard',
    fields: [
      const ContentFieldDef(key: 'titleEn', label: 'Title (English)', hint: 'e.g. Early Morning Irrigation', required: true),
      const ContentFieldDef(key: 'titleMr', label: 'Title (Marathi)', hint: 'e.g. पहाटे पाणी द्या', required: true),
      const ContentFieldDef(key: 'descEn', label: 'Description (English)', hint: 'Tip details...', multiline: true),
      const ContentFieldDef(key: 'descMr', label: 'Description (Marathi)', hint: 'मराठीत...', multiline: true),
      const ContentFieldDef(key: 'icon', label: 'Icon Name', hint: 'e.g. lightbulb, pest_control, compost, water_drop'),
      const ContentFieldDef(key: 'color', label: 'Color', hint: 'e.g. green, orange, brown, blue, teal'),
    ],
    defaults: [],
  ),
  ContentSection(
    id: 'dashboard_banner',
    name: 'Dashboard Banner',
    marathiName: 'डॅशबोर्ड बॅनर',
    icon: Icons.campaign_rounded,
    color: Colors.deepPurple,
    description: 'Announcement banners on dashboard',
    fields: [
      const ContentFieldDef(key: 'title', label: 'Title', hint: 'e.g. New Feature!', required: true),
      const ContentFieldDef(key: 'message', label: 'Message', hint: 'Banner details...', multiline: true),
      const ContentFieldDef(key: 'marathiMessage', label: 'Marathi Message', hint: 'मराठीत संदेश...', multiline: true),
      const ContentFieldDef(key: 'actionRoute', label: 'Action Route', hint: 'e.g. /weather, /crops (optional)'),
      const ContentFieldDef(key: 'color', label: 'Color', hint: 'e.g. green, blue, orange'),
    ],
    defaults: [],
  ),
];

class StaticContentProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'app_content';

  final Map<String, List<ContentCard>> _contentCache = {};
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get cards for a section (returns cached if available)
  List<ContentCard> getCards(String sectionId) {
    return _contentCache[sectionId] ?? [];
  }

  /// Fetch all cards for a section from Firestore
  Future<void> fetchSection(String sectionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection(_collection)
          .where('_section', isEqualTo: sectionId)
          .orderBy('_sortOrder')
          .get();

      _contentCache[sectionId] = snapshot.docs
          .map((doc) => ContentCard.fromDoc(doc))
          .where((c) => c.isActive)
          .toList();
    } catch (e) {
      // If index not ready, fetch without ordering
      try {
        final snapshot = await _db
            .collection(_collection)
            .where('_section', isEqualTo: sectionId)
            .get();
        _contentCache[sectionId] = snapshot.docs
            .map((doc) => ContentCard.fromDoc(doc))
            .where((c) => c.isActive)
            .toList();
      } catch (e2) {
        _error = e2.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all sections at once (for initial load)
  Future<void> fetchAllSections() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db.collection(_collection).get();
      _contentCache.clear();

      for (final doc in snapshot.docs) {
        final card = ContentCard.fromDoc(doc);
        if (card.isActive) {
          _contentCache.putIfAbsent(card.section, () => []).add(card);
        }
      }

      // Sort each section by sortOrder
      for (final key in _contentCache.keys) {
        _contentCache[key]!.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new content card
  Future<bool> addCard(String sectionId, Map<String, dynamic> data, {int? sortOrder}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final docData = {
        ...data,
        '_section': sectionId,
        '_sortOrder': sortOrder ?? (_contentCache[sectionId]?.length ?? 0),
        '_isActive': true,
        '_createdAt': Timestamp.now(),
        '_updatedAt': Timestamp.now(),
      };
      await _db.collection(_collection).add(docData);
      await fetchSection(sectionId);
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

  /// Update an existing content card
  Future<bool> updateCard(String cardId, String sectionId, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      data['_updatedAt'] = Timestamp.now();
      data['_section'] = sectionId;
      await _db.collection(_collection).doc(cardId).update(data);
      await fetchSection(sectionId);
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

  /// Delete a content card
  Future<bool> deleteCard(String cardId, String sectionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _db.collection(_collection).doc(cardId).delete();
      _contentCache[sectionId]?.removeWhere((c) => c.id == cardId);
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

  /// Get item count for a section
  Future<int> getSectionCount(String sectionId) async {
    try {
      final snapshot = await _db
          .collection(_collection)
          .where('_section', isEqualTo: sectionId)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Check if a section has any content in Firestore
  bool hasContent(String sectionId) {
    return (_contentCache[sectionId]?.isNotEmpty) ?? false;
  }
}
