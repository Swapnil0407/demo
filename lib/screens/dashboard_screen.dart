/// Dashboard screen with image cards, bottom navigation, and drawer
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/static_content_provider.dart';
import '../utils/app_theme.dart';
import '../utils/translations.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/glass_card.dart';
import '../widgets/animated_card.dart';

class _FeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String route;
  final String imageUrl;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.route,
    required this.imageUrl,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StaticContentProvider>(context, listen: false)
          .fetchSection('farming_tips');
    });
  }

  // Get translated title based on route
  String _getTitle(String route, String lang) {
    switch (route) {
      case '/weather':
        return AppTranslations.weather.get(lang);
      case '/smart-scan':
        return AppTranslations.translate('Smart Scan', 'स्मार्ट स्कैन', 'स्मार्ट स्कॅन', lang);
      case '/disease':
        return AppTranslations.diseaseDetection.get(lang);
      case '/crops':
        return AppTranslations.crops.get(lang);
      case '/soil':
        return AppTranslations.soilAnalysis.get(lang);
      case '/calendar':
        return AppTranslations.cropCalendar.get(lang);
      case '/irrigation':
        return AppTranslations.irrigation.get(lang);
      case '/fertilizer':
        return AppTranslations.fertilizer.get(lang);
      case '/pesticides':
        return AppTranslations.pesticides.get(lang);
      case '/market':
        return AppTranslations.market.get(lang);
      case '/equipment':
        return AppTranslations.equipment.get(lang);
      case '/organic':
        return AppTranslations.organicFarming.get(lang);
      case '/gallery':
        return AppTranslations.gallery.get(lang);
      case '/profile':
        return AppTranslations.profile.get(lang);
      default:
        return '';
    }
  }

  // Get translated subtitle based on route
  String _getSubtitle(String route, String lang) {
    switch (route) {
      case '/weather':
        return AppTranslations.translate('Live forecast', 'लाइव पूर्वानुमान', 'थेट अंदाज', lang);
      case '/smart-scan':
        return AppTranslations.translate('Crop/Soil ID', 'फसल/मिट्टी पहचान', 'पीक/माती ओळख', lang);
      case '/disease':
        return AppTranslations.translate('Scan & detect', 'स्कैन और पहचान', 'स्कॅन आणि ओळख', lang);
      case '/crops':
        return AppTranslations.translate('Seeds & yields', 'बीज और उपज', 'बियाणे आणि उत्पादन', lang);
      case '/soil':
        return AppTranslations.translate('Types & pH', 'प्रकार और पीएच', 'प्रकार आणि pH', lang);
      case '/calendar':
        return AppTranslations.translate('Sow & harvest', 'बुवाई और कटाई', 'पेरणी आणि कापणी', lang);
      case '/irrigation':
        return AppTranslations.translate('Water mgmt', 'जल प्रबंधन', 'पाणी व्यवस्थापन', lang);
      case '/fertilizer':
        return AppTranslations.translate('NPK guide', 'NPK गाइड', 'NPK मार्गदर्शक', lang);
      case '/pesticides':
        return AppTranslations.translate('Pest control', 'कीट नियंत्रण', 'कीटक नियंत्रण', lang);
      case '/market':
        return AppTranslations.translate('Mandi prices', 'मंडी भाव', 'मंडी दर', lang);
      case '/equipment':
        return AppTranslations.translate('Farm tools', 'खेती के औजार', 'शेतीची साधने', lang);
      case '/organic':
        return AppTranslations.translate('Natural farm', 'प्राकृतिक खेती', 'नैसर्गिक शेती', lang);
      case '/gallery':
        return AppTranslations.translate('Scan history', 'स्कैन इतिहास', 'स्कॅन इतिहास', lang);
      case '/profile':
        return AppTranslations.translate('Account & settings', 'खाता और सेटिंग्स', 'खाते आणि सेटिंग्ज', lang);
      default:
        return '';
    }
  }

  // ─── Featured hero cards ──────────────────────────────────
  final List<_FeatureItem> _featured = [
    _FeatureItem(
      icon: Icons.cloud_rounded,
      title: 'Weather',
      subtitle: 'Live forecast',
      color: Colors.blue,
      route: '/weather',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d5/Amber_Summer_Clouds.jpg/400px-Amber_Summer_Clouds.jpg',
    ),
    _FeatureItem(
      icon: Icons.image_search_rounded,
      title: 'Smart Scan',
      subtitle: 'Crop/Soil ID',
      color: Colors.deepOrange,
      route: '/smart-scan',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/47/Tomato_leaf_with_late_blight.jpg/400px-Tomato_leaf_with_late_blight.jpg',
    ),
    _FeatureItem(
      icon: Icons.camera_alt_rounded,
      title: 'Disease AI',
      subtitle: 'Scan & detect',
      color: Colors.orange,
      route: '/disease',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/47/Tomato_leaf_with_late_blight.jpg/400px-Tomato_leaf_with_late_blight.jpg',
    ),
    _FeatureItem(
      icon: Icons.local_florist_rounded,
      title: 'Plant ID',
      subtitle: 'Identify plants',
      color: Colors.green,
      route: '/plant-identify',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/41/Sunflower_from_Silesia2.jpg/400px-Sunflower_from_Silesia2.jpg',
    ),
  ];

  // ─── Crop & Soil ────────────────────────────────────────
  final List<_FeatureItem> _cropSoil = [
    _FeatureItem(
      icon: Icons.eco_rounded,
      title: 'Crops',
      subtitle: 'Seeds & yields',
      color: AppTheme.primaryGreen,
      route: '/crops',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/88/Jowar.JPG/400px-Jowar.JPG',
    ),
    _FeatureItem(
      icon: Icons.terrain_rounded,
      title: 'Soil',
      subtitle: 'Types & pH',
      color: Colors.brown,
      route: '/soil',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e4/Stagnogley.JPG/400px-Stagnogley.JPG',
    ),
    _FeatureItem(
      icon: Icons.calendar_month_rounded,
      title: 'Crop Calendar',
      subtitle: 'Sow & harvest',
      color: Colors.deepPurple,
      route: '/calendar',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/51/Raised_bed_garden.jpg/400px-Raised_bed_garden.jpg',
    ),
  ];

  // ─── Inputs & Protection ────────────────────────────────
  final List<_FeatureItem> _inputs = [
    _FeatureItem(
      icon: Icons.water_drop_rounded,
      title: 'Irrigation',
      subtitle: 'Water mgmt',
      color: Colors.cyan,
      route: '/irrigation',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a0/Drip_irrigation.jpg/400px-Drip_irrigation.jpg',
    ),
    _FeatureItem(
      icon: Icons.science_rounded,
      title: 'Fertilizer',
      subtitle: 'NPK guide',
      color: Colors.teal,
      route: '/fertilizer',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/31/Vermicompost.JPG/400px-Vermicompost.JPG',
    ),
    _FeatureItem(
      icon: Icons.pest_control_rounded,
      title: 'Pesticides',
      subtitle: 'Pest control',
      color: Colors.red,
      route: '/pesticides',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/44/Crop_duster_spraying.jpg/400px-Crop_duster_spraying.jpg',
    ),
  ];

  // ─── Market & Resources ─────────────────────────────────
  final List<_FeatureItem> _resources = [
    _FeatureItem(
      icon: Icons.store_rounded,
      title: 'Market',
      subtitle: 'Mandi prices',
      color: Colors.indigo,
      route: '/market',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/80/Dambulla_produce.jpg/400px-Dambulla_produce.jpg',
    ),
    _FeatureItem(
      icon: Icons.agriculture_rounded,
      title: 'Equipment',
      subtitle: 'Farm tools',
      color: Colors.blueGrey,
      route: '/equipment',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b8/Fendt_922_Vario.jpg/400px-Fendt_922_Vario.jpg',
    ),
    _FeatureItem(
      icon: Icons.grass_rounded,
      title: 'Organic',
      subtitle: 'Natural farm',
      color: Colors.lightGreen,
      route: '/organic',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/cd/Organic_garden.jpg/400px-Organic_garden.jpg',
    ),
    _FeatureItem(
      icon: Icons.photo_library_rounded,
      title: 'Gallery',
      subtitle: 'Scan history',
      color: Colors.purple,
      route: '/gallery',
      imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a8/Rice_Field.jpg/400px-Rice_Field.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriSmart AI'),
        actions: [
          if (authProvider.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings_rounded),
              tooltip: AppTranslations.adminPanel.get(lang),
              onPressed: () => Navigator.pushNamed(context, '/admin'),
            ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      drawer: const CustomDrawer(),
      body: _currentIndex == 0
          ? _buildHomeContent(authProvider, lang)
          : _currentIndex == 1
              ? _buildExploreContent(context, lang)
              : _buildActivityContent(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: AppTranslations.home.get(lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore_rounded),
            label: AppTranslations.explore.get(lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_rounded),
            label: AppTranslations.activity.get(lang),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(AuthProvider authProvider, String lang) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Welcome card ──────────────────────────────────
          AnimatedCard(
            index: 0,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authProvider.isAuthenticated
                        ? '${AppTranslations.translate('Hello', 'नमस्ते', 'नमस्कार', lang)}, ${authProvider.displayName}! '
                        : '${AppTranslations.translate('Welcome to', 'में आपका स्वागत है', 'मध्ये आपले स्वागत आहे', lang)} AgriSmart AI! ',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    authProvider.isAuthenticated
                        ? AppTranslations.yourSmartFarmingAssistant.get(lang)
                        : AppTranslations.exploreSmartFarmingFeatures.get(lang),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wb_sunny_rounded,
                            color: Colors.yellowAccent, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          AppTranslations.greatDayForFarming.get(lang),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Featured: Weather & Disease AI ─────────────────
          _buildSectionHeader(
            context,
            icon: Icons.star_rounded,
            title: AppTranslations.quickActions.get(lang),
            color: Colors.amber,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = MediaQuery.of(context).size.width < 600;
              if (isMobile) {
                return SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _featured.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 220,
                        child: _buildHeroCard(context, _featured[index], index),
                      );
                    },
                  ),
                );
              }
              return Row(
                children: _featured.asMap().entries.map((e) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: e.key == 0 ? 0 : 5,
                        right: e.key == _featured.length - 1 ? 0 : 5,
                      ),
                      child: _buildHeroCard(context, e.value, e.key),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 24),

          // ── Crop & Soil ────────────────────────────────────
          _buildSectionHeader(
            context,
            icon: Icons.eco_rounded,
            title: AppTranslations.cropAndSoil.get(lang),
            color: AppTheme.primaryGreen,
          ),
          const SizedBox(height: 12),
          _buildCategoryGrid(_cropSoil, 3, startIndex: 2),

          const SizedBox(height: 24),

          // ── Inputs & Protection ────────────────────────────
          _buildSectionHeader(
            context,
            icon: Icons.shield_rounded,
            title: AppTranslations.inputsAndProtection.get(lang),
            color: Colors.teal,
          ),
          const SizedBox(height: 12),
          _buildCategoryGrid(_inputs, 3, startIndex: 5),

          const SizedBox(height: 24),

          // ── Market & Resources ─────────────────────────────
          _buildSectionHeader(
            context,
            icon: Icons.storefront_rounded,
            title: AppTranslations.marketAndResources.get(lang),
            color: Colors.indigo,
          ),
          const SizedBox(height: 12),
          _buildCategoryGrid(_resources, 4, startIndex: 8),

          const SizedBox(height: 24),

          // ── Tips ───────────────────────────────────────────
          _buildSectionHeader(
            context,
            icon: Icons.tips_and_updates_rounded,
            title: AppTranslations.farmingTips.get(lang),
            color: Colors.amber,
          ),
          const SizedBox(height: 12),

          // Dynamic farming tips from provider (fallback to hardcoded)
          ..._buildFarmingTips(context),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Builds farming tips from provider (Firestore) or falls back to defaults
  static const _defaultTips = [
    {'titleEn': 'Early Morning Irrigation', 'titleMr': 'पहाटे पाणी द्या', 'descEn': 'Water your crops early morning to reduce evaporation and prevent fungal diseases.', 'descMr': 'पहाटे पाणी दिल्यास बाष्पीभवन कमी होते आणि बुरशीजन्य रोग टाळता येतात.', 'icon': 'lightbulb', 'color': 'green'},
    {'titleEn': 'Neem Oil for Pest Control', 'titleMr': 'कडुनिंबाचे तेल कीटक नियंत्रणासाठी', 'descEn': 'Use organic neem oil spray to control aphids and whiteflies naturally.', 'descMr': 'नैसर्गिक कीटकनाशक म्हणून कडुनिंबाचे तेल फवारा. माव्या आणि पांढऱ्या माशीवर प्रभावी.', 'icon': 'pest_control', 'color': 'orange'},
    {'titleEn': 'Use Organic Compost', 'titleMr': 'सेंद्रिय खत वापरा', 'descEn': 'Apply vermicompost and FYM to improve soil health, water retention and crop yield.', 'descMr': 'गांडूळ खत आणि शेणखत वापरल्यास जमिनीचे आरोग्य सुधारते, पाणी टिकवून ठेवण्याची क्षमता वाढते.', 'icon': 'compost', 'color': 'brown'},
    {'titleEn': 'Crop Rotation Benefits', 'titleMr': 'पीक फेरपालट करा', 'descEn': 'Rotate legumes with cereals to fix nitrogen naturally and reduce pest buildup.', 'descMr': 'कडधान्य आणि धान्य पिकांची फेरपालट केल्यास नैसर्गिकरीत्या नत्र मिळतो व कीड कमी होते.', 'icon': 'rotate_left', 'color': 'teal'},
    {'titleEn': 'Drip Irrigation Saves Water', 'titleMr': 'ठिबक सिंचन वापरा', 'descEn': 'Drip irrigation uses 30-50% less water than flood irrigation. Government subsidies available.', 'descMr': 'ठिबक सिंचनामुळे ३०-५०% पाणी वाचते. सरकारी अनुदान उपलब्ध आहे.', 'icon': 'water_drop', 'color': 'blue'},
    {'titleEn': 'Mulching Reduces Moisture Loss', 'titleMr': 'आच्छादन (मल्चिंग) करा', 'descEn': 'Use crop residues or plastic mulch to conserve soil moisture and suppress weeds.', 'descMr': 'पिकांचे अवशेष किंवा प्लास्टिक मल्चिंग वापरून जमिनीतील ओलावा टिकवा आणि तण नियंत्रण करा.', 'icon': 'wb_sunny', 'color': 'deepOrange'},
  ];

  static IconData _iconFromName(String? name) {
    switch (name) {
      case 'lightbulb': return Icons.lightbulb_rounded;
      case 'pest_control': return Icons.pest_control_rounded;
      case 'compost': return Icons.compost_rounded;
      case 'rotate_left': return Icons.rotate_left_rounded;
      case 'water_drop': return Icons.water_drop_rounded;
      case 'wb_sunny': return Icons.wb_sunny_rounded;
      case 'agriculture': return Icons.agriculture_rounded;
      case 'eco': return Icons.eco_rounded;
      case 'science': return Icons.science_rounded;
      default: return Icons.lightbulb_rounded;
    }
  }

  static Color _colorFromName(String? name) {
    switch (name) {
      case 'green': return Colors.green;
      case 'orange': return Colors.orange;
      case 'brown': return Colors.brown;
      case 'teal': return Colors.teal;
      case 'blue': return Colors.blue;
      case 'deepOrange': return Colors.deepOrange;
      case 'amber': return Colors.amber;
      case 'purple': return Colors.purple;
      case 'red': return Colors.red;
      default: return Colors.green;
    }
  }

  List<Widget> _buildFarmingTips(BuildContext context) {
    final provider = Provider.of<StaticContentProvider>(context);
    final cards = provider.getCards('farming_tips');
    final tips = cards.isNotEmpty
        ? cards.map((c) => c.data).toList()
        : _defaultTips;

    final widgets = <Widget>[];
    for (int i = 0; i < tips.length; i++) {
      final tip = tips[i];
      final color = _colorFromName(tip['color']?.toString());
      if (i > 0) widgets.add(const SizedBox(height: 10));
      widgets.add(_buildTipCard(
        index: 12 + i,
        icon: _iconFromName(tip['icon']?.toString()),
        iconColor: color,
        bgColor: color,
        titleEn: tip['titleEn']?.toString() ?? '',
        titleMr: tip['titleMr']?.toString() ?? '',
        descEn: tip['descEn']?.toString() ?? '',
        descMr: tip['descMr']?.toString() ?? '',
      ));
    }
    return widgets;
  }

  // ── Section header with icon, title and optional Marathi subtitle ──
  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 17,
                    )),
            if (subtitle != null)
              Text(subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  )),
          ],
        ),
        const Spacer(),
        Container(
          width: 40,
          height: 3,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  // ── Hero card for featured items (Weather, Disease AI) ──
  Widget _buildHeroCard(BuildContext context, _FeatureItem feature, int index) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;
    
    return AnimatedCard(
      index: index,
      onTap: () => Navigator.pushNamed(context, feature.route),
      child: Container(
        height: MediaQuery.of(context).size.width < 600 ? 200 : 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: feature.color.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                feature.imageUrl,
                fit: BoxFit.cover,
                headers: const {'User-Agent': 'AgriSmartAI/1.0 Flutter App'},
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          feature.color.withValues(alpha: 0.3),
                          feature.color.withValues(alpha: 0.1),
                        ],
                      ),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                          color: feature.color, strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        feature.color.withValues(alpha: 0.4),
                        feature.color.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                  child: Icon(feature.icon, size: 48, color: feature.color),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.2, 0.5, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(feature.icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_getTitle(feature.route, lang),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                                shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                              )),
                          const SizedBox(height: 2),
                          Text(_getSubtitle(feature.route, lang),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.9),
                                shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
                              )),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded,
                        color: Colors.white.withValues(alpha: 0.8), size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Category grid ──
  Widget _buildCategoryGrid(List<_FeatureItem> items, int cols,
      {int startIndex = 0}) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return SizedBox(
              width: 150,
              child: _buildFeatureCard(context, items[index], startIndex + index),
            );
          },
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.88,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildFeatureCard(context, items[index], startIndex + index);
      },
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    _FeatureItem feature,
    int index,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;
    
    return AnimatedCard(
      index: index + 1,
      onTap: () => Navigator.pushNamed(context, feature.route),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: feature.color.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              Image.network(
                feature.imageUrl,
                fit: BoxFit.cover,
                headers: const {
                  'User-Agent': 'AgriSmartAI/1.0 Flutter App'
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          feature.color.withValues(alpha: 0.3),
                          feature.color.withValues(alpha: 0.1),
                        ],
                      ),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: feature.color,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          feature.color.withValues(alpha: 0.4),
                          feature.color.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                    child: Icon(feature.icon, size: 60, color: feature.color),
                  );
                },
              ),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.3),
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.3, 0.6, 1.0],
                  ),
                ),
              ),

              // Content
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(feature.icon, color: Colors.white, size: 26,
                      shadows: const [Shadow(blurRadius: 6, color: Colors.black54)]),
                    const SizedBox(height: 6),
                    Text(
                      _getTitle(feature.route, lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                        shadows: [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getSubtitle(feature.route, lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.9),
                        shadows: const [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExploreContent(BuildContext context, String lang) {
    final items = [
      {'icon': Icons.cloud_rounded, 'route': '/weather', 'color': Colors.blue},
      {'icon': Icons.camera_alt_rounded, 'route': '/disease', 'color': Colors.orange},
      {'icon': Icons.eco_rounded, 'route': '/crops', 'color': AppTheme.primaryGreen},
      {'icon': Icons.terrain_rounded, 'route': '/soil', 'color': Colors.brown},
      {'icon': Icons.calendar_month_rounded, 'route': '/calendar', 'color': Colors.deepPurple},
      {'icon': Icons.water_drop_rounded, 'route': '/irrigation', 'color': Colors.cyan},
      {'icon': Icons.science_rounded, 'route': '/fertilizer', 'color': Colors.teal},
      {'icon': Icons.pest_control_rounded, 'route': '/pesticides', 'color': Colors.red},
      {'icon': Icons.store_rounded, 'route': '/market', 'color': Colors.indigo},
      {'icon': Icons.agriculture_rounded, 'route': '/equipment', 'color': Colors.blueGrey},
      {'icon': Icons.grass_rounded, 'route': '/organic', 'color': Colors.lightGreen},
      {'icon': Icons.photo_library_rounded, 'route': '/gallery', 'color': Colors.purple},
      {'icon': Icons.person_rounded, 'route': '/profile', 'color': Colors.teal},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final route = item['route'] as String;
        return AnimatedCard(
          index: index,
          onTap: () => Navigator.pushNamed(context, route),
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
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (item['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item['icon'] as IconData,
                      color: item['color'] as Color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getTitle(route, lang),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getSubtitle(route, lang),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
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
    );
  }

  Widget _buildActivityContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No recent activity',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start scanning crops or exploring features!',
            style: TextStyle(color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard({
    required int index,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String titleEn,
    required String titleMr,
    required String descEn,
    required String descMr,
  }) {
    return AnimatedCard(
      index: index,
      child: GlassCard(
        margin: EdgeInsets.zero,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titleEn,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(titleMr,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.green.shade800)),
                  const SizedBox(height: 4),
                  Text(descEn,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(descMr,
                      style: TextStyle(
                          fontSize: 11, color: Colors.green.shade700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
