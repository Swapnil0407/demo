/// Organic Farming screen - ZBNF, natural farming, composting, certification
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _organicMethodImages = {
  'Zero Budget Natural Farming (ZBNF)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/32/Root_nodules.JPG/320px-Root_nodules.JPG',
  'Vermicomposting': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c8/Vermicompost.jpg/320px-Vermicompost.jpg',
  'Integrated Organic Farming System': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e6/Organic_farm.jpg/320px-Organic_farm.jpg',
  'Biodynamic Farming': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/47/Biodynamic_preparations.jpg/320px-Biodynamic_preparations.jpg',
  'Dashagavya': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1f/Cow_dung_cakes.jpg/320px-Cow_dung_cakes.jpg',
  'Permaculture': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0d/Permaculture_garden.jpg/320px-Permaculture_garden.jpg',
};

class OrganicScreen extends StatelessWidget {
  const OrganicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('Organic Farming / सेंद्रिय शेती',
                    style: TextStyle(fontSize: 14)),
                background: Container(
                  decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                ),
              ),
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                indicatorColor: Colors.white,
                tabs: [
                  Tab(icon: Icon(Icons.eco, size: 18), text: 'Methods'),
                  Tab(icon: Icon(Icons.compost, size: 18), text: 'Compost'),
                  Tab(icon: Icon(Icons.card_membership, size: 18), text: 'Certification'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildMethodsTab(context),
              _buildCompostTab(context),
              _buildCertificationTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ..._methods.asMap().entries.map((e) {
          final m = e.value;
          return AnimatedCard(
            index: e.key,
            onTap: () => _showMethodDetail(context, m),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
              ),
              child: Row(
                children: [
                  NetworkImageBox(
                    imageUrl: _organicMethodImages[m['name']] ?? '',
                    width: 50,
                    height: 50,
                    borderRadius: 14,
                    fallbackIcon: m['icon'] as IconData,
                    fallbackColor: m['color'] as Color,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m['name'] as String,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        Text(m['marathi'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(m['tagline'] as String,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 11,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: Colors.grey.shade400),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showMethodDetail(BuildContext context, Map<String, dynamic> m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollCtrl) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text(m['name'] as String,
                  style: Theme.of(context).textTheme.headlineSmall),
              Text(m['marathi'] as String,
                  style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 12),
              Text(m['description'] as String,
                  style: const TextStyle(fontSize: 13, height: 1.5)),
              const SizedBox(height: 16),
              _sectionTitle('🌱 Key Principles', Colors.green),
              ...(m['principles'] as List<String>)
                  .map((p) => _bulletPoint(p, Colors.green)),
              const SizedBox(height: 12),
              _sectionTitle('📋 Steps / कृती', Colors.blue),
              ...(m['steps'] as List<String>)
                  .map((s) => _bulletPoint(s, Colors.blue)),
              const SizedBox(height: 12),
              _sectionTitle('✅ Benefits / फायदे', Colors.teal),
              ...(m['benefits'] as List<String>)
                  .map((b) => _bulletPoint(b, Colors.teal)),
              const SizedBox(height: 12),
              _sectionTitle('🇮🇳 मराठी मार्गदर्शन', Colors.orange),
              ...(m['marathiGuide'] as List<String>)
                  .map((t) => _bulletPoint(t, Colors.orange)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompostTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ..._compostMethods.asMap().entries.map((e) {
          final c = e.value;
          return AnimatedCard(
            index: e.key,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(c['icon'] as IconData,
                          color: c['color'] as Color, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c['name'] as String,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                            Text(c['marathi'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(c['time'] as String,
                            style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 11,
                                fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(c['description'] as String,
                      style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                          height: 1.4)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: (c['materials'] as List<String>)
                        .map((mat) => Chip(
                              label: Text(mat,
                                  style: const TextStyle(fontSize: 10)),
                              backgroundColor: (c['color'] as Color)
                                  .withValues(alpha: 0.1),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(c['marathiTip'] as String,
                        style: TextStyle(
                            color: Colors.orange.shade800,
                            fontSize: 11,
                            height: 1.4)),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCertificationTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            '🏅 Organic Certification in India\nIndia has two certification systems:\n1. Third-party certification under NPOP\n2. PGS-India (Participatory Guarantee System)\n\nसेंद्रिय प्रमाणपत्र - भारतात दोन प्रणाली आहेत',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ).animate().fadeIn(),
        const SizedBox(height: 12),
        ..._certifications.asMap().entries.map((e) {
          final cert = e.value;
          return AnimatedCard(
            index: e.key,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (cert['color'] as Color).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(cert['icon'] as IconData,
                            color: cert['color'] as Color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cert['name'] as String,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                            Text(cert['marathi'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(cert['description'] as String,
                      style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                          height: 1.4)),
                  const SizedBox(height: 8),
                  ...(cert['details'] as List<String>)
                      .map((d) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 14,
                                    color: cert['color'] as Color),
                                const SizedBox(width: 6),
                                Expanded(
                                    child: Text(d,
                                        style: const TextStyle(
                                            fontSize: 12, height: 1.3))),
                              ],
                            ),
                          )),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(cert['marathiNote'] as String,
                        style: TextStyle(
                            color: Colors.orange.shade800,
                            fontSize: 11,
                            height: 1.4)),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 15, color: color)),
    );
  }

  Widget _bulletPoint(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 10),
          Expanded(
              child:
                  Text(text, style: const TextStyle(fontSize: 13, height: 1.4))),
        ],
      ),
    );
  }
}

final List<Map<String, dynamic>> _methods = [
  {
    'name': 'Zero Budget Natural Farming (ZBNF)',
    'marathi': 'शून्य बजेट नैसर्गिक शेती',
    'tagline': 'Subhash Palekar method - no external inputs',
    'icon': Icons.eco,
    'color': Colors.green,
    'description': 'Developed by Padma Shri Subhash Palekar, ZBNF eliminates all chemical fertilizers and pesticides. It relies on 4 key formulations: Jeevamrut, Beejamrut, Acchadana (Mulching), and Whapasa (moisture). Karnataka & Andhra Pradesh have adopted it at state level.',
    'principles': [
      'No chemical fertilizer, pesticide, or herbicide',
      'No purchased organic inputs - use only farm-produced inputs',
      'Desi cow-based preparations (1 cow per 30 acres)',
      'Multi-layer cropping & intercropping for biodiversity',
    ],
    'steps': [
      '1. Beejamrut: Seed treatment with desi cow dung + urine + lime',
      '2. Jeevamrut: 200L drum - 10kg desi cow dung + 10L cow urine + 2kg jaggery + 2kg pulse flour + handful of soil. Ferment 48 hrs.',
      '3. Acchadana: Cover soil with crop residue (straw mulch) to conserve moisture',
      '4. Whapasa: Maintain optimal moisture - no flood irrigation, only sprinkler/drip',
      '5. Apply Jeevamrut every 15 days via drip or spray',
    ],
    'benefits': [
      'Zero input cost - all materials from own farm',
      'Soil health improves within 3 years',
      'Water requirement reduces by 40-50%',
      'Premium price for chemical-free produce',
    ],
    'marathiGuide': [
      'देशी गाईचे शेण + गोमूत्र वापरा (देशी गाय, संकरित नाही)',
      'जीवामृत: 200 लिटर ड्रममध्ये - 10 किलो शेण + 10 लिटर गोमूत्र + 2 किलो गूळ + 2 किलो बेसन + मूठभर माती. 48 तास आंबवा.',
      'बीजामृत: 5 किलो शेण + 5 लिटर गोमूत्र + 50 ग्रॅम चुना + 20 लिटर पाणी. बियाणे भिजवा.',
      'आच्छादन: पिकांचे अवशेष (पाचट) शेतात पसरवा - ओलावा टिकतो.',
    ],
  },
  {
    'name': 'Vermicomposting',
    'marathi': 'गांडूळ खत निर्मिती',
    'tagline': 'Earthworm-based composting for rich humus',
    'icon': Icons.bug_report,
    'color': Colors.brown,
    'description': 'Vermicomposting uses earthworms (mainly Eisenia fetida) to convert organic waste into nutrient-rich compost. 1 kg of worms processes 1 kg of waste daily. Vermicompost contains 5x more N, 7x more P, 11x more K than regular soil.',
    'principles': [
      'Use Eisenia fetida (Red Wiggler) or Eudrilus eugeniae worms',
      'Maintain moisture at 60-70%, temperature 20-30°C',
      'Avoid citrus, onion, garlic, and oily waste',
      'Beds should be 3ft wide, 1ft high, any length',
    ],
    'steps': [
      '1. Prepare bed: 3ft × 1ft × any length under shade',
      '2. Layer: 6 inch partially decomposed cow dung as base',
      '3. Add semi-dried organic waste on top',
      '4. Release 1 kg earthworms per 1 sq meter',
      '5. Cover with jute bags, sprinkle water every 2-3 days',
      '6. Ready in 45-60 days - harvest by heap method',
    ],
    'benefits': [
      'NPK: 1.5-2.0% N, 0.9-1.7% P, 1.5-2.4% K',
      'Contains beneficial microbes, enzymes, growth hormones',
      'Improves soil structure and water-holding capacity',
      'Can earn ₹5000-10000/month from sale of vermicompost',
    ],
    'marathiGuide': [
      'गांडूळ: Eisenia fetida (लाल गांडूळ) वापरा - 1 किलो = ₹300-500',
      'बेड: 3 फूट रुंद × 1 फूट उंच, सावलीत बनवा',
      'कच्चा माल: अर्धकुजलेले शेणखत + भाजीपाला कचरा + पालापाचोळा',
      'काळजी: 60-70% ओलावा ठेवा, 45-60 दिवसांत तयार होते',
      'विक्री: ₹8-12/किलो - 1 बेडमधून दरमहा ₹5000+ उत्पन्न',
    ],
  },
  {
    'name': 'Integrated Organic Farming System',
    'marathi': 'एकात्मिक सेंद्रिय शेती पद्धती',
    'tagline': 'Combining crops, livestock, fishery & compost',
    'icon': Icons.account_tree,
    'color': Colors.teal,
    'description': 'IOFS combines crop production, animal husbandry, fishery, and composting in a self-sustaining cycle. Waste from one component becomes input for another, achieving near-zero waste and maximum resource utilization.',
    'principles': [
      'Crop rotation: Legume → Cereal → Oilseed cycle',
      'Integrate dairy (2 desi cows) for dung & urine',
      'Farm pond for fish culture + irrigation water',
      'Biogas from cow dung for cooking + slurry for fields',
    ],
    'steps': [
      '1. Designate areas: 70% crop, 10% dairy shed, 10% compost, 10% pond',
      '2. Maintain 2-4 desi cows for milk, dung, urine',
      '3. Set up biogas plant (2 cubic meter for 2 cows)',
      '4. Start vermicompost units using cow dung + crop residue',
      '5. Use farm pond for duck/fish culture + supplementary irrigation',
      '6. Grow trap crops & border crops for natural pest control',
    ],
    'benefits': [
      'Self-sufficient farming - minimal external inputs',
      'Multiple income streams: crops + milk + compost + fish',
      'Ecological balance and biodiversity conservation',
      'Eligible for PKVY scheme support up to ₹50,000/ha',
    ],
    'marathiGuide': [
      'शेतकऱ्यांनी 2-4 देशी गायी ठेवाव्या - शेण, गोमूत्र मिळते',
      '70% जमीन पीक, 10% गोठा, 10% कंपोस्ट, 10% शेततळे',
      'बायोगॅस प्लांट बांधा - स्वयंपाकासाठी गॅस + शेतासाठी स्लरी',
      'शेततळ्यात मासेपालन करा + सिंचनासाठी पाणी वापरा',
    ],
  },
  {
    'name': 'Biodynamic Farming',
    'marathi': 'जैवगतिक शेती',
    'tagline': 'Moon-phase based farming with herbal preparations',
    'icon': Icons.nightlight_round,
    'color': Colors.deepPurple,
    'description': 'Based on Rudolf Steiner\'s agricultural philosophy, biodynamic farming follows lunar and planetary cycles for sowing and harvesting. Uses special preparations (BD 500-508) made from herbs, minerals, and animal products.',
    'principles': [
      'Follow biodynamic calendar for sowing/harvesting',
      'BD 500 (horn manure) for soil activation',
      'BD 501 (horn silica) for photosynthesis enhancement',
      'Compost preparations BD 502-507 from yarrow, chamomile, nettle, oak bark, dandelion, valerian',
    ],
    'steps': [
      '1. Prepare BD 500: Fill cow horn with cow dung, bury Sep-Mar',
      '2. Stir BD 500 in 60L water for 1 hour, spray on soil in evening',
      '3. Use biodynamic calendar for sowing (leaf/fruit/root days)',
      '4. Add herbal preparations (502-507) to compost heap',
      '5. Spray BD 501 early morning for light reception',
    ],
    'benefits': [
      'Highest quality produce - intense flavors',
      'Demeter certification commands 30-50% premium',
      'Self-sustaining farm ecosystem',
      'Follows cosmic rhythms for optimal growth',
    ],
    'marathiGuide': [
      'BD 500: गाईच्या शिंगात शेण भरून सप्टें-मार्च पुरून ठेवा',
      'BD 500 ला 60 लिटर पाण्यात 1 तास हलवा, संध्याकाळी फवारा',
      'जैवगतिक दिनदर्शिकेनुसार पेरणी करा - पान/फळ/मूळ दिवस',
      'कंपोस्ट मध्ये BD 502-507 तयारी मिसळा',
    ],
  },
  {
    'name': 'Dashagavya',
    'marathi': 'दशगव्य',
    'tagline': 'Traditional Vedic preparation from cow products',
    'icon': Icons.spa,
    'color': Colors.amber,
    'description': 'Dashagavya is a traditional bio-enhancer made from 10 cow products. Promoted by Dr. Natarajan of Tamil Nadu, it acts as a growth promoter, pest repellent, and immunity booster for crops.',
    'principles': [
      'Made from 10 ingredients: 5 cow products + 5 plant products',
      'Acts as fertilizer, fungicide, and insect repellent',
      'Enhances crop immunity and fruit quality',
      'Can be applied as foliar spray or with irrigation',
    ],
    'steps': [
      '1. Mix: Cow dung (7kg) + Cow urine (3L) + Cow milk (2L) + Curd (2L) + Ghee (1L)',
      '2. Add: Sugarcane juice (3L) + Coconut water (3L) + Ripe banana (12 nos)',
      '3. Add: Toddy or Grape juice (2L) + Tender coconut (3L)',
      '4. Ferment: Mix in earthen pot, stir daily for 18-21 days',
      '5. Dilute: 3-5% solution (3L in 100L water) for spraying',
      '6. Apply every 15-20 days at flowering and fruiting stage',
    ],
    'benefits': [
      'Complete nutrition + pest protection in one solution',
      'Increases yield by 15-25% in most crops',
      'Improves fruit size, color, taste, and shelf life',
      'Very low cost - all materials locally available',
    ],
    'marathiGuide': [
      'दशगव्य: 7 किलो शेण + 3 लि गोमूत्र + 2 लि दूध + 2 लि दही + 1 लि तूप',
      'उसाचा रस 3 लि + नारळ पाणी 3 लि + 12 पिकलेली केळी + 2 लि द्राक्ष रस',
      'मातीच्या भांड्यात 18-21 दिवस आंबवा, रोज हलवा',
      '3% द्रावण (3 लि 100 लि पाण्यात) फवारणीसाठी वापरा',
    ],
  },
  {
    'name': 'Permaculture',
    'marathi': 'शाश्वत शेती (परमाकल्चर)',
    'tagline': 'Designing sustainable food forests',
    'icon': Icons.forest,
    'color': Colors.green.shade800,
    'description': 'Permaculture creates self-maintaining agricultural ecosystems modeled on natural forests. Designed by Bill Mollison & David Holmgren, it uses zones, layers (canopy, under-story, shrub, ground cover), and guilds for permanent agriculture.',
    'principles': [
      'Observe and interact with nature before design',
      'Catch and store energy (water, sunlight, wind)',
      'Produce no waste - every output is an input elsewhere',
      'Design from patterns to details (zone planning)',
    ],
    'steps': [
      '1. Zone planning: Zone 0 (home) → Zone 5 (wilderness)',
      '2. Zone 1: Kitchen garden with herbs, greens, daily harvest',
      '3. Zone 2: Fruit trees, poultry, composting',
      '4. Zone 3: Main crops, food forest, farm pond',
      '5. Zone 4: Timber, fodder, wild harvesting',
      '6. Implement water harvesting: swales, rain gardens, mulch basins',
    ],
    'benefits': [
      'Self-sustaining system once established (3-5 years)',
      'Year-round food production from diverse layers',
      'Minimal maintenance after initial design',
      'Carbon sequestration and climate resilience',
    ],
    'marathiGuide': [
      'झोन नियोजन: घराजवळ भाजीपाला, दूर फळझाडे, शेवटी जंगल',
      'पाणी पुनर्भरण: स्वेल्स (चर), रेन गार्डन, आच्छादन',
      'फळ वन (Food Forest): 7 स्तर - उंच झाडे ते जमिनीवरील आच्छादन',
      '3-5 वर्षांत स्वयंपोषी प्रणाली तयार होते',
    ],
  },
];

final List<Map<String, dynamic>> _compostMethods = [
  {
    'name': 'Jeevamrut (जीवामृत)',
    'marathi': 'जीवामृत - जमिनीला जिवंत करणारे अमृत',
    'icon': Icons.science,
    'color': Colors.green,
    'time': '48 hours',
    'description': 'Powerful microbial culture that multiplies beneficial soil microorganisms. 200L Jeevamrut contains 1800 crore microorganisms. Apply every 15 days.',
    'materials': ['Cow dung 10kg', 'Cow urine 10L', 'Jaggery 2kg', 'Pulse flour 2kg', 'Soil handful', 'Water 200L'],
    'marathiTip': '200 लिटर ड्रममध्ये मिसळा, 48 तास सावलीत ठेवा, दिवसातून 2 वेळा हलवा. 7 दिवसांत वापरा. एकरी 200 लिटर ठिबकमधून किंवा फवारणीने द्या.',
  },
  {
    'name': 'Beejamrut (बीजामृत)',
    'marathi': 'बीजामृत - बियाणे प्रक्रियेसाठी',
    'icon': Icons.grain,
    'color': Colors.amber,
    'time': '12 hours',
    'description': 'Organic seed treatment solution that protects seeds from soil-borne diseases and gives a healthy start. Replaces chemical seed treatment (Thiram, Carbendazim).',
    'materials': ['Cow dung 5kg', 'Cow urine 5L', 'Lime 50g', 'Soil handful', 'Water 20L'],
    'marathiTip': '20 लिटर पाण्यात 5 किलो शेण + 5 लि गोमूत्र + 50 ग्रॅम चुना + मूठभर माती मिसळा. 12 तास ठेवा. पेरणीपूर्वी बियाणे 20 मिनिटे भिजवून सावलीत वाळवा.',
  },
  {
    'name': 'NADEP Compost (नाडेप खत)',
    'marathi': 'नाडेप कंपोस्ट - नारायण देवराव पंढरीपांडे पद्धत',
    'icon': Icons.layers,
    'color': Colors.brown,
    'time': '90-120 days',
    'description': 'Developed by Narayan Devrao Pandharipande of Yavatmal. A tank (12ft × 5ft × 3ft) is filled in layers with farm waste, cow dung slurry, and soil. Produces 3-4 tonnes of compost per filling.',
    'materials': ['Farm waste 1400kg', 'Cow dung 100kg', 'Soil 100kg', 'Water as needed', 'Brick/stone tank'],
    'marathiTip': 'टाकी: 12×5×3 फूट विटांची बांधा. थर: 6 इंच शेतातील कचरा + शेणाचे सारवण + 2 इंच माती. असे 5-6 थर द्या. 15 दिवसांनी पलटी करा. 90-120 दिवसांत तयार.',
  },
  {
    'name': 'Panchagavya (पंचगव्य)',
    'marathi': 'पंचगव्य - पाच गाय उत्पादने',
    'icon': Icons.local_drink,
    'color': Colors.orange,
    'time': '21 days',
    'description': 'Made from 5 cow products: dung, urine, milk, curd, ghee. Acts as growth promoter and immunity booster. Increases beneficial microbial population in soil.',
    'materials': ['Cow dung 7kg', 'Cow ghee 1kg', 'Cow urine 10L', 'Cow milk 3L', 'Cow curd 2L', 'Jaggery 3L', 'Banana 12 nos', 'Water 10L'],
    'marathiTip': '7 किलो शेण + 1 किलो तूप मिसळा 3 दिवस ठेवा. नंतर 10 लि गोमूत्र + 3 लि दूध + 2 लि दही + 3 लि गूळ पाणी + 12 केळी. 15-21 दिवस आंबवा. 3% फवारणी करा.',
  },
  {
    'name': 'Amrut Mitti (अमृत माती)',
    'marathi': 'अमृत माती - सुपीक माती तयार करणे',
    'icon': Icons.landscape,
    'color': Colors.teal,
    'time': '30-45 days',
    'description': 'A method to create nutrient-rich soil for raised beds and vegetable cultivation. Uses alternating layers of biomass, cow dung, and Jeevamrut. Can grow vegetables without any external fertilizer.',
    'materials': ['Dry biomass', 'Green biomass', 'Cow dung', 'Jeevamrut', 'Soil', 'Jaggery water'],
    'marathiTip': 'उंच वाफ्यात: 6 इंच सुके गवत + 3 इंच हिरवे गवत + शेण सारवण + जीवामृत + 2 इंच माती. 3-4 थर द्या. 30-45 दिवसांत भाजीपाला लागवडीसाठी सुपीक माती तयार.',
  },
  {
    'name': 'Green Manuring (हिरवळीचे खत)',
    'marathi': 'हिरवळीचे खत - ताग, धैंचा',
    'icon': Icons.grass,
    'color': Colors.lightGreen,
    'time': '45-60 days',
    'description': 'Growing leguminous crops like Dhaincha (Sesbania), Sunhemp (Crotalaria), or Cowpea and ploughing them into soil at flowering stage. Adds 20-30 kg N/ha and improves organic matter.',
    'materials': ['Dhaincha seed 25kg/ha', 'OR Sunhemp 30kg/ha', 'OR Cowpea 20kg/ha'],
    'marathiTip': 'पावसाळ्यापूर्वी (मे-जून) ताग/धैंचा पेरा. 45-60 दिवसांनी फुलोऱ्यात नांगरून टाका. एकरी 20-30 किलो नायट्रोजन मिळते. जमिनीत सेंद्रिय कर्ब वाढतो.',
  },
];

final List<Map<String, dynamic>> _certifications = [
  {
    'name': 'NPOP - Third Party Certification',
    'marathi': 'NPOP - तृतीय पक्ष प्रमाणपत्र',
    'icon': Icons.verified,
    'color': Colors.green,
    'description': 'National Programme for Organic Production (NPOP) under APEDA/FSSAI. Required for export and premium domestic retail. 3-year conversion period.',
    'details': [
      'Apply through APEDA accredited certification bodies (26 in India)',
      'Major certifiers: INDOCERT, IMO, OneCert, Lacon, SGS',
      'Cost: ₹15,000-40,000 per year (group certification cheaper)',
      '3-year transition period: Year 1-2 "In-conversion", Year 3 "Organic"',
      'Annual inspection + soil & product testing required',
      'Valid for export to EU, USA, Korea, Japan, Switzerland',
      'Government subsidy under PKVY & MOVCDNER schemes',
    ],
    'marathiNote': 'NPOP प्रमाणपत्र APEDA मान्यताप्राप्त संस्थांमार्फत मिळते. 3 वर्षे रूपांतर कालावधी. निर्यातीसाठी आवश्यक. PKVY योजनेतून सवलत मिळते.',
  },
  {
    'name': 'PGS-India (Participatory Guarantee)',
    'marathi': 'PGS-भारत (सहभागी हमी प्रणाली)',
    'icon': Icons.groups,
    'color': Colors.blue,
    'description': 'PGS-India is a farmer-group based certification system. Cheaper and quicker than NPOP. Valid for domestic market only. Run by MOVCDNER under Ministry of Agriculture.',
    'details': [
      'Minimum 5 farmers form a Local Group',
      'Peer inspection by fellow farmers - no external auditor',
      'Registration FREE on pgsindia-ncof.gov.in portal',
      'Green certificate in 1 year (vs 3 years in NPOP)',
      'PGS-Green: Chemical-free, PGS-Organic: Fully organic',
      'Valid for domestic retail, Organic India branding',
      'Government support under Paramparagat Krishi Vikas Yojana (PKVY)',
    ],
    'marathiNote': 'PGS-भारत: 5 शेतकऱ्यांचा गट करा. pgsindia-ncof.gov.in वर नोंदणी करा - विनामूल्य. शेतकऱ्यांची परस्पर तपासणी. 1 वर्षात PGS-Green प्रमाणपत्र मिळते.',
  },
  {
    'name': 'FSSAI Organic Logo (Jaivik Bharat)',
    'marathi': 'FSSAI जैविक भारत लोगो',
    'icon': Icons.eco,
    'color': Colors.teal,
    'description': 'FSSAI mandates that all organic food sold in India must carry the "Jaivik Bharat" logo with either NPOP or PGS certification number for traceability.',
    'details': [
      'All packaged organic food must have Jaivik Bharat logo',
      'Must display NPOP or PGS certification number',
      'QR code for traceability to farm',
      'FSSAI license required for organic food business',
      'Penalties for false organic claims under FSS Act',
    ],
    'marathiNote': 'कोणत्याही सेंद्रिय अन्न उत्पादनावर "जैविक भारत" लोगो + NPOP/PGS नंबर असणे आवश्यक. खोट्या सेंद्रिय दाव्यावर FSS Act अंतर्गत दंड.',
  },
  {
    'name': 'Government Schemes for Organic',
    'marathi': 'सेंद्रिय शेतीसाठी शासकीय योजना',
    'icon': Icons.account_balance,
    'color': Colors.orange,
    'description': 'Multiple Central & State government schemes support organic farming transition with financial assistance, training, and market linkage.',
    'details': [
      'PKVY (Paramparagat Krishi Vikas Yojana): ₹50,000/ha over 3 years',
      'MOVCDNER: ₹25,000/ha for NE region organic farming',
      'Rashtriya Krishi Vikas Yojana (RKVY): State-specific organic support',
      'Maharashtra: Javik Krishi Vikas Yojana - ₹10,000/ha additional',
      'NABARD: Organic farming term loans at 6-7% interest',
      'Training: Free training through KVK (Krishi Vigyan Kendra)',
      'Market: Organic mandi, direct marketing through FPOs',
    ],
    'marathiNote': 'PKVY: 3 वर्षांत ₹50,000/हेक्टर अनुदान. KVK मध्ये मोफत प्रशिक्षण मिळते. NABARD कडून 6-7% व्याजदरात कर्ज. FPO मार्फत थेट बाजारपेठ.',
  },
];
