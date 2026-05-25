/// Soil information screen with search and detailed soil types
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/soil_model.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _soilImages = {
  'Alluvial Soil': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e5/Alluvial_plain_of_Var_river.jpg/320px-Alluvial_plain_of_Var_river.jpg',
  'Black Soil (Regur)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5a/Vertisol.jpg/320px-Vertisol.jpg',
  'Red Soil': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/Red_soil_India.jpg/320px-Red_soil_India.jpg',
  'Laterite Soil': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/40/Laterite.jpg/320px-Laterite.jpg',
  'Desert (Arid) Soil': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a7/Thar_Desert.jpg/320px-Thar_Desert.jpg',
  'Mountain Soil': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d1/Terrace_field_yunnan_china_denoised.jpg/320px-Terrace_field_yunnan_china_denoised.jpg',
};

class SoilScreen extends StatefulWidget {
  const SoilScreen({super.key});

  @override
  State<SoilScreen> createState() => _SoilScreenState();
}

class _SoilScreenState extends State<SoilScreen> {
  final _searchController = TextEditingController();
  List<SoilModel> _allSoils = [];
  List<SoilModel> _filteredSoils = [];

  @override
  void initState() {
    super.initState();
    _allSoils = SoilModel.getAllSoils();
    _filteredSoils = _allSoils;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSoils(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSoils = _allSoils;
      } else {
        _filteredSoils = _allSoils
            .where((soil) =>
                soil.name.toLowerCase().contains(query.toLowerCase()) ||
                soil.hindiName.contains(query) ||
                soil.marathiName.contains(query) ||
                soil.bestCrops.any(
                    (crop) => crop.toLowerCase().contains(query.toLowerCase())))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Soil Information'),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: _filterSoils,
                decoration: InputDecoration(
                  hintText: 'Search soils or crops...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final soil = _filteredSoils[index];
                return AnimatedCard(
                  index: index,
                  onTap: () => _showSoilDetail(context, soil),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Soil image
                        NetworkImageBox(
                          imageUrl: _soilImages[soil.name] ?? '',
                          fallbackIcon: Icons.terrain_rounded,
                          fallbackColor: Colors.brown,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                soil.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                soil.hindiName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              if (soil.marathiName.isNotEmpty)
                                Text(
                                  'मराठी: ${soil.marathiName}',
                                  style: TextStyle(
                                    color: Colors.brown.shade600,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _buildChip('pH: ${soil.phRange}'),
                                  _buildChip(soil.color),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 16, color: Colors.grey.shade400),
                      ],
                    ),
                  ),
                );
              },
              childCount: _filteredSoils.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.primaryGreen,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showSoilDetail(BuildContext context, SoilModel soil) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SoilDetailScreen(soil: soil),
      ),
    );
  }
}

/// Soil detail screen with full information
class _SoilDetailScreen extends StatelessWidget {
  final SoilModel soil;

  const _SoilDetailScreen({required this.soil});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(soil.name),
              background: AppBarBackgroundImage(
                imageUrl: _soilImages[soil.name] ?? '',
                fallbackIcon: Icons.terrain_rounded,
                fallbackColor: Colors.brown,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hindi name
                  Text(
                    soil.hindiName,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ).animate().fadeIn(),
                  if (soil.marathiName.isNotEmpty)
                    Text(
                      'मराठी: ${soil.marathiName}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.brown.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ).animate().fadeIn(),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    soil.description,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ).animate().fadeIn(delay: 100.ms),

                  // Marathi Description
                  if (soil.marathiDescription.isNotEmpty) ...[                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.brown.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.brown.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.translate_rounded, size: 18, color: Colors.brown.shade700),
                              const SizedBox(width: 6),
                              Text('मराठीत (वर्णन)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.brown.shade800,
                                    fontSize: 14,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            soil.marathiDescription,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.brown.shade900,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 150.ms),
                  ],
                  const SizedBox(height: 20),

                  // Info cards
                  _buildInfoRow('pH Range', soil.phRange, Icons.science_rounded),
                  _buildInfoRow('Color', soil.color, Icons.palette_rounded),

                  const SizedBox(height: 20),

                  // Characteristics
                  _buildSection(
                    context,
                    title: 'Key Characteristics',
                    icon: Icons.checklist_rounded,
                    items: soil.characteristics,
                  ),

                  const SizedBox(height: 16),

                  // Best Crops
                  _buildSection(
                    context,
                    title: 'Best Crops',
                    icon: Icons.eco_rounded,
                    items: soil.bestCrops,
                    isChip: true,
                  ),

                  const SizedBox(height: 16),

                  // Fertilizers
                  _buildSection(
                    context,
                    title: 'Recommended Fertilizers',
                    icon: Icons.water_drop_rounded,
                    items: soil.fertilizers,
                    isChip: true,
                  ),

                  const SizedBox(height: 16),

                  // Regions
                  _buildSection(
                    context,
                    title: 'Major Regions',
                    icon: Icons.location_on_rounded,
                    items: soil.regions,
                  ),

                  // Marathi Tips
                  if (soil.marathiTips.isNotEmpty) ...[                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.tips_and_updates_rounded, size: 22, color: Colors.brown.shade700),
                        const SizedBox(width: 8),
                        Text('शेतकऱ्यांसाठी मराठी टिप्स',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.brown.shade800,
                                )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...soil.marathiTips.asMap().entries.map((entry) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.brown.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.brown.shade200),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.brown.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Text('${entry.key + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.brown.shade800,
                                    )),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(entry.value,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.brown.shade900,
                                    )),
                              ),
                            ],
                          ),
                        )),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 22),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<String> items,
    bool isChip = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 22),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isChip)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map((item) => Chip(
                      label: Text(item, style: const TextStyle(fontSize: 13)),
                      backgroundColor:
                          AppTheme.primaryGreen.withValues(alpha: 0.1),
                    ))
                .toList(),
          )
        else
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 16)),
                    Expanded(
                        child: Text(item,
                            style: const TextStyle(
                                fontSize: 14, height: 1.4))),
                  ],
                ),
              )),
      ],
    );
  }
}
