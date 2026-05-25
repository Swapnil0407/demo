/// Crops & Seeds screen with detailed crop information
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/crop_model.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _cropImages = {
  'Rice': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8a/Oryza_sativa_at_Kew.jpg/320px-Oryza_sativa_at_Kew.jpg',
  'Wheat': 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b4/Wheat_close-up.JPG/320px-Wheat_close-up.JPG',
  'Cotton': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/56/CottonPlant.JPG/320px-CottonPlant.JPG',
  'Sugarcane': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3b/Sugarcane_in_Goa.jpg/320px-Sugarcane_in_Goa.jpg',
  'Soybean': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/15/Soybean.USDA.jpg/320px-Soybean.USDA.jpg',
  'Maize': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/78/Ab_food_06.jpg/320px-Ab_food_06.jpg',
  'Groundnut': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/96/Peanuts_%28Arachis_hypogaea%29_-_in_ass._colours.jpg/320px-Peanuts_%28Arachis_hypogaea%29_-_in_ass._colours.jpg',
  'Mustard': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/11/Mustard_field_in_Punjab.jpg/320px-Mustard_field_in_Punjab.jpg',
  'Potato': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/Patates.jpg/320px-Patates.jpg',
  'Chickpea': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4f/Sa-fern-kansen.jpg/320px-Sa-fern-kansen.jpg',
  'Onion': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/25/Onion_on_White.JPG/320px-Onion_on_White.JPG',
  'Turmeric': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5b/Curcuma_longa_roots.jpg/320px-Curcuma_longa_roots.jpg',
  'Jowar (Sorghum)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/eb/Sorghum_bicolor03.jpg/320px-Sorghum_bicolor03.jpg',
  'Bajra (Pearl Millet)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/Pearl_millet_after_harvesting.jpg/320px-Pearl_millet_after_harvesting.jpg',
  'Grapes': 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/bb/Table_grapes_on_vine.jpg/320px-Table_grapes_on_vine.jpg',
};

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CropModel> _allCrops = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _allCrops = CropModel.getSampleCrops();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<CropModel> _getCropsBySeason(String? season) {
    if (season == null) return _allCrops;
    return _allCrops.where((c) => c.season == season).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 130,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Crops & Seeds'),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Kharif'),
                Tab(text: 'Rabi'),
                Tab(text: 'Zaid'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildCropList(_getCropsBySeason(null)),
            _buildCropList(_getCropsBySeason('Kharif')),
            _buildCropList(_getCropsBySeason('Rabi')),
            _buildCropList(_getCropsBySeason('Zaid')),
          ],
        ),
      ),
    );
  }

  Widget _buildCropList(List<CropModel> crops) {
    if (crops.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.eco_outlined, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'No crops in this season',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: crops.length,
      itemBuilder: (context, index) {
        final crop = crops[index];
        return AnimatedCard(
          index: index,
          onTap: () => _openCropDetail(context, crop),
          child: Hero(
            tag: 'crop_${crop.id}',
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                    // Crop image
                    NetworkImageBox(
                      imageUrl: _cropImages[crop.name] ?? '',
                      width: 56,
                      height: 56,
                      borderRadius: 12,
                      fallbackIcon: Icons.grass_rounded,
                      fallbackColor: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            crop.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            crop.hindiName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                          if (crop.marathiName.isNotEmpty)
                            Text(
                              'मराठी: ${crop.marathiName}',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _buildTag(crop.season,
                                  color: _getSeasonColor(crop.season)),
                              _buildTag('₹${crop.marketPrice.round()}/Q',
                                  color: Colors.orange),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildTag(String text, {Color color = AppTheme.primaryGreen}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getSeasonColor(String season) {
    switch (season) {
      case 'Kharif':
        return Colors.green;
      case 'Rabi':
        return Colors.blue;
      case 'Zaid':
        return Colors.orange;
      default:
        return AppTheme.primaryGreen;
    }
  }

  void _openCropDetail(BuildContext context, CropModel crop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CropDetailScreen(crop: crop),
      ),
    );
  }
}

/// Detailed crop information screen with animations
class _CropDetailScreen extends StatelessWidget {
  final CropModel crop;

  const _CropDetailScreen({required this.crop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(crop.name),
              background: AppBarBackgroundImage(
                imageUrl: _cropImages[crop.name] ?? '',
                fallbackIcon: Icons.grass_rounded,
                fallbackColor: AppTheme.primaryGreen,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Text(
                    crop.description,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ).animate().fadeIn(),

                  // Marathi Description
                  if (crop.marathiDescription.isNotEmpty) ...[                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.translate_rounded, size: 18, color: Colors.green.shade700),
                              const SizedBox(width: 6),
                              Text('मराठीत (वर्णन)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green.shade800,
                                    fontSize: 14,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            crop.marathiDescription,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.green.shade900,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms),
                  ],

                  const SizedBox(height: 20),

                  // Quick Info Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                    children: [
                      _buildInfoTile('Season', crop.season,
                          Icons.calendar_month_rounded, Colors.blue),
                      _buildInfoTile('Market Price', '₹${crop.marketPrice.round()}/Q',
                          Icons.currency_rupee_rounded, Colors.orange),
                      _buildInfoTile('Water', '${crop.waterRequirement.round()} mm',
                          Icons.water_drop_rounded, Colors.cyan),
                      _buildInfoTile('Yield', crop.expectedYield,
                          Icons.trending_up_rounded, Colors.green),
                    ],
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 20),

                  // Details
                  _buildDetailRow('Soil Type', crop.soilType, Icons.terrain_rounded),
                  _buildDetailRow('Sowing Time', crop.sowingTime, Icons.access_time_rounded),
                  _buildDetailRow('Harvest Time', crop.harvestTime, Icons.agriculture_rounded),
                  _buildDetailRow('Growing Period', crop.growingPeriod, Icons.timelapse_rounded),

                  const SizedBox(height: 20),

                  // Major States
                  Text('Major Growing States',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: crop.majorStates
                        .map((state) => Chip(
                              label: Text(state),
                              avatar: const Icon(Icons.location_on_rounded,
                                  size: 16),
                              backgroundColor:
                                  AppTheme.primaryGreen.withValues(alpha: 0.1),
                            ))
                        .toList(),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 20),

                  // Fertilizers
                  Text('Recommended Fertilizers',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: crop.fertilizers
                        .map((f) => Chip(
                              label: Text(f),
                              backgroundColor:
                                  Colors.orange.withValues(alpha: 0.1),
                            ))
                        .toList(),
                  ).animate().fadeIn(delay: 500.ms),

                  // Marathi Tips
                  if (crop.marathiTips.isNotEmpty) ...[                    const SizedBox(height: 20),
                    Text('शेतकऱ्यांसाठी मराठी टिप्स',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.green.shade800,
                            )),
                    const SizedBox(height: 8),
                    ...crop.marathiTips.asMap().entries.map((entry) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Text('${entry.key + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.green.shade800,
                                    )),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(entry.value,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.green.shade900,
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

  Widget _buildInfoTile(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: color)),
                Text(label,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
