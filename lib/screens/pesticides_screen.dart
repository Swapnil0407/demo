/// Pesticides & Pest Control screen with detailed Indian agri pest data
library;

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _chemicalImages = {
  'Imidacloprid 17.8% SL': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/da/Imidacloprid-3D-balls.png/320px-Imidacloprid-3D-balls.png',
  'Chlorpyrifos 20% EC': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Chlorpyrifos-3D-balls.png/320px-Chlorpyrifos-3D-balls.png',
  'Mancozeb 75% WP': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Mancozeb.svg/320px-Mancozeb.svg.png',
  'Carbendazim 50% WP': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/Carbendazim.svg/320px-Carbendazim.svg.png',
  'Lambda Cyhalothrin 5% EC': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3c/Lambda-cyhalothrin.svg/320px-Lambda-cyhalothrin.svg.png',
  'Glyphosate 41% SL': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Glyphosate-3D-balls.png/320px-Glyphosate-3D-balls.png',
};
const _organicPestImages = {
  'Neem Oil (Azadirachtin)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f4/Neem_%28Azadirachta_indica%29_in_Hyderabad_W_IMG_6976.jpg/320px-Neem_%28Azadirachta_indica%29_in_Hyderabad_W_IMG_6976.jpg',
  'Dashaparni Ark': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d5/Neem_leaves.jpg/320px-Neem_leaves.jpg',
  'Trichoderma viride': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/98/Trichoderma_viride_01.jpg/320px-Trichoderma_viride_01.jpg',
  'Beauveria bassiana': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/71/Beauveria_bassiana_on_caterpillar.jpg/320px-Beauveria_bassiana_on_caterpillar.jpg',
  'Jeevamrut': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1f/Cow_dung_cakes.jpg/320px-Cow_dung_cakes.jpg',
  'Pheromone Traps': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3d/Pheromone_trap.jpg/320px-Pheromone_trap.jpg',
};
const _pestImages = {
  'American Bollworm': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2d/Helicoverpa_armigera.jpg/320px-Helicoverpa_armigera.jpg',
  'Pink Bollworm': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0e/Pink_bollworm.jpg/320px-Pink_bollworm.jpg',
  'Fall Armyworm': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/27/Spodoptera_frugiperda1.jpg/320px-Spodoptera_frugiperda1.jpg',
  'Fruit Fly': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/57/Bactrocera_dorsalis.jpg/320px-Bactrocera_dorsalis.jpg',
  'White Grub': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/67/Phyllophaga_sp.jpg/320px-Phyllophaga_sp.jpg',
  'Aphids (Mava)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9a/Aphids_on_broccoli.jpg/320px-Aphids_on_broccoli.jpg',
  'Stem Borer': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Chilo_partellus.jpg/320px-Chilo_partellus.jpg',
  'Thrips': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/63/Thrips_tabaci.jpg/320px-Thrips_tabaci.jpg',
};

class PesticidesScreen extends StatelessWidget {
  const PesticidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              expandedHeight: 130,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('Pest Control / कीड नियंत्रण'),
                background: Container(
                  decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                ),
              ),
              bottom: const TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(text: 'Chemical'),
                  Tab(text: 'Bio / Organic'),
                  Tab(text: 'Common Pests'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildChemicalList(),
              _buildOrganicList(),
              _buildPestList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChemicalList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _chemicalPesticides.length,
      itemBuilder: (context, index) {
        final p = _chemicalPesticides[index];
        return AnimatedCard(
          index: index,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p['color'].withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: NetworkImageBox(
                        imageUrl: _chemicalImages[p['name']] ?? '',
                        width: 40,
                        height: 40,
                        borderRadius: 8,
                        fallbackIcon: Icons.science_rounded,
                        fallbackColor: p['color'],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(p['marathiName'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _toxicityColor(p['toxicity']).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(p['toxicity'],
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                              color: _toxicityColor(p['toxicity']))),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p['description'], style: const TextStyle(fontSize: 13, height: 1.4)),
                const SizedBox(height: 6),
                Text(p['marathiDesc'], style: TextStyle(fontSize: 12, color: Colors.green.shade800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip('Target: ${p['target']}', Colors.red),
                    _chip('Dose: ${p['dose']}', Colors.blue),
                    _chip('Price: ${p['price']}', Colors.orange),
                    _chip('PHI: ${p['phi']}', Colors.purple),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrganicList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _organicPesticides.length,
      itemBuilder: (context, index) {
        final p = _organicPesticides[index];
        return AnimatedCard(
          index: index,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: NetworkImageBox(
                        imageUrl: _organicPestImages[p['name']] ?? '',
                        width: 40,
                        height: 40,
                        borderRadius: 8,
                        fallbackIcon: Icons.eco_rounded,
                        fallbackColor: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(p['marathiName'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                        ],
                      ),
                    ),
                    _chip('Organic ✅', Colors.green),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p['description'], style: const TextStyle(fontSize: 13, height: 1.4)),
                const SizedBox(height: 6),
                Text(p['preparation'], style: TextStyle(fontSize: 12, color: Colors.brown.shade700, fontStyle: FontStyle.italic)),
                const SizedBox(height: 4),
                Text(p['marathiPrep'], style: TextStyle(fontSize: 12, color: Colors.green.shade800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip('Target: ${p['target']}', Colors.orange),
                    _chip('Cost: ${p['cost']}', Colors.teal),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPestList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _commonPests.length,
      itemBuilder: (context, index) {
        final p = _commonPests[index];
        return AnimatedCard(
          index: index,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: NetworkImageBox(
                        imageUrl: _pestImages[p['name']] ?? '',
                        width: 40,
                        height: 40,
                        borderRadius: 8,
                        fallbackIcon: Icons.bug_report_rounded,
                        fallbackColor: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(p['marathiName'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Affected Crops: ${p['crops']}', style: const TextStyle(fontSize: 13)),
                Text('Symptoms: ${p['symptoms']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
                const SizedBox(height: 4),
                Text('Control: ${p['control']}', style: TextStyle(fontSize: 12, color: Colors.green.shade700)),
                Text('मराठी: ${p['marathiControl']}', style: TextStyle(fontSize: 12, color: Colors.green.shade900)),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _toxicityColor(String toxicity) {
    if (toxicity.contains('High')) return Colors.red;
    if (toxicity.contains('Moderate')) return Colors.orange;
    return Colors.green;
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

final List<Map<String, dynamic>> _chemicalPesticides = [
  {'name': 'Imidacloprid 17.8% SL', 'marathiName': 'इमिडाक्लोप्रिड', 'description': 'Systemic insecticide for sucking pests. Most widely used in India for cotton, rice, vegetables.', 'marathiDesc': 'रस शोषणाऱ्या कीटकांसाठी. कापूस, तांदूळ, भाजीपाल्यात वापर.', 'target': 'Aphids, Jassids, Whitefly', 'dose': '0.5 ml/L', 'price': '₹250-400/100ml', 'toxicity': 'Moderate', 'phi': '14 days', 'color': Colors.blue},
  {'name': 'Chlorpyrifos 20% EC', 'marathiName': 'क्लोरपायरीफॉस', 'description': 'Broad-spectrum organophosphate for soil and foliar pests. Effective against termites, cutworms, bollworm.', 'marathiDesc': 'व्यापक श्रेणी कीटकनाशक. वाळवी, बोंड अळी, कटवर्म प्रभावी.', 'target': 'Termites, Bollworm, Cutworm', 'dose': '2.5 ml/L', 'price': '₹200-350/L', 'toxicity': 'High', 'phi': '15 days', 'color': Colors.red},
  {'name': 'Mancozeb 75% WP', 'marathiName': 'मॅन्कोझेब', 'description': 'Contact fungicide for leaf spot, blight, and downy mildew. Protectant action - apply before disease onset.', 'marathiDesc': 'पानावरील डाग, करपा, दवणी रोगासाठी. संपर्क बुरशीनाशक - रोगापूर्वी फवारा.', 'target': 'Late Blight, Downy Mildew', 'dose': '2.5 g/L', 'price': '₹300-500/kg', 'toxicity': 'Low', 'phi': '7 days', 'color': Colors.green},
  {'name': 'Carbendazim 50% WP', 'marathiName': 'कार्बेन्डाझिम', 'description': 'Systemic fungicide effective against wilt, powdery mildew, and anthracnose. Used in soybean, chili, grapes.', 'marathiDesc': 'मर रोग, भुरी, ऍन्थ्रॅक्नोझसाठी प्रणालीगत बुरशीनाशक. सोयाबीन, मिरची, द्राक्षात वापर.', 'target': 'Wilt, Powdery Mildew', 'dose': '1 g/L', 'price': '₹200-350/500g', 'toxicity': 'Low', 'phi': '10 days', 'color': Colors.teal},
  {'name': 'Lambda Cyhalothrin 5% EC', 'marathiName': 'लॅम्बडा सायहॅलोथ्रिन', 'description': 'Synthetic pyrethroid for bollworm, pod borer, and fruit borer in cotton, pulses, and vegetables.', 'marathiDesc': 'बोंड अळी, शेंग पोखरणारी अळी यासाठी. कापूस, कडधान्य, भाजीपाल्यात वापर.', 'target': 'Bollworm, Pod Borer', 'dose': '1 ml/L', 'price': '₹300-500/250ml', 'toxicity': 'Moderate', 'phi': '7 days', 'color': Colors.orange},
  {'name': 'Glyphosate 41% SL', 'marathiName': 'ग्लायफोसेट (तणनाशक)', 'description': 'Non-selective systemic herbicide for total weed control. Used pre-planting or in orchards. Kills all vegetation.', 'marathiDesc': 'एकूण तण नियंत्रणासाठी तणनाशक. लावणीपूर्वी किंवा फळबागेत वापर. सर्व वनस्पती मारतो.', 'target': 'All weeds (non-selective)', 'dose': '8-10 ml/L', 'price': '₹350-500/L', 'toxicity': 'Moderate', 'phi': '21 days', 'color': Colors.brown},
];

final List<Map<String, dynamic>> _organicPesticides = [
  {'name': 'Neem Oil (Azadirachtin)', 'marathiName': 'कडुनिंबाचे तेल', 'description': 'Natural insecticide from neem seeds. Repels and disrupts growth of 200+ insect species. Safe for beneficial insects.', 'target': 'Aphids, Whitefly, Mites, Caterpillars', 'cost': '₹200-400/L', 'preparation': 'Mix 5 ml neem oil + 1 ml liquid soap in 1 litre water. Spray in evening.', 'marathiPrep': '5 मिली कडुनिंबाचे तेल + 1 मिली लिक्विड साबण 1 लिटर पाण्यात. संध्याकाळी फवारा.'},
  {'name': 'Dashaparni Ark', 'marathiName': 'दशपर्णी अर्क', 'description': 'Traditional Marathi organic preparation using 10 different leaf extracts. Effective against sucking pests and caterpillars.', 'target': 'Sucking pests, Caterpillars', 'cost': '₹50-80/L (homemade)', 'preparation': 'Soak neem, karanj, nisturd, tulsi + 7 other leaves in cow urine for 30 days.', 'marathiPrep': 'कडुनिंब, करंज, निरगुडी, तुळस + 7 पानांचा गोमूत्रात 30 दिवस भिजवा. गाळून फवारा.'},
  {'name': 'Trichoderma viride', 'marathiName': 'ट्रायकोडर्मा', 'description': 'Biological fungicide (beneficial fungus). Controls soil-borne diseases like wilt, root rot, damping off. Seed treatment and soil application.', 'target': 'Wilt, Root Rot, Damping Off', 'cost': '₹80-150/kg', 'preparation': 'Seed treatment: 5-10 g/kg seed. Soil: 2.5 kg/acre mixed with FYM.', 'marathiPrep': 'बीजप्रक्रिया: 5-10 ग्रॅम/किलो बियाणे. जमिनीत: 2.5 किलो/एकर शेणखतात मिसळा.'},
  {'name': 'Beauveria bassiana', 'marathiName': 'ब्युव्हेरिया बॅसियाना', 'description': 'Entomopathogenic fungus that infects and kills insects. Effective against white grub, stem borer, and bollworm.', 'target': 'White Grub, Stem Borer, Bollworm', 'cost': '₹100-200/kg', 'preparation': 'Mix 5 g/L water, spray on foliage in evening. Repeat every 10-15 days.', 'marathiPrep': '5 ग्रॅम/लिटर पाण्यात मिसळा, संध्याकाळी फवारा. दर 10-15 दिवसांनी पुन्हा करा.'},
  {'name': 'Jeevamrut', 'marathiName': 'जीवामृत', 'description': 'Fermented cow dung-urine preparation. Boosts soil microbiology and plant immunity. Core of Zero Budget Natural Farming (ZBNF).', 'target': 'Soil health, Plant immunity', 'cost': '₹20-30/L (homemade)', 'preparation': '10 kg cow dung + 5-10 L cow urine + 2 kg jaggery + 2 kg gram flour + handful soil in 200 L water. Ferment 48 hrs.', 'marathiPrep': '10 किलो शेण + 5-10 लिटर गोमूत्र + 2 किलो गूळ + 2 किलो बेसन + मूठभर माती 200 लिटर पाण्यात. 48 तास आंबवा.'},
  {'name': 'Pheromone Traps', 'marathiName': 'फेरोमोन सापळे', 'description': 'Synthetic hormone traps that attract and trap male moths. Used for monitoring and mass trapping of bollworm, fruit fly, stem borer.', 'target': 'Bollworm, Fruit Fly, Stem Borer', 'cost': '₹30-50/trap + ₹15-25/lure', 'preparation': 'Install 5-8 traps/acre at canopy height. Replace lure every 3-4 weeks.', 'marathiPrep': '5-8 सापळे/एकर पिकाच्या उंचीवर लावा. दर 3-4 आठवड्यांनी ल्युअर बदला.'},
];

final List<Map<String, dynamic>> _commonPests = [
  {'name': 'American Bollworm', 'marathiName': 'अमेरिकन बोंड अळी (हेलिकोव्हर्पा)', 'crops': 'Cotton, Chickpea, Tomato, Chili', 'symptoms': 'Bore holes in bolls/fruits, frass/excrement on bolls', 'control': 'HaNPV, Pheromone traps, Bt cotton, Lambda Cyhalothrin', 'marathiControl': 'HaNPV 250 LE/हेक्टर, फेरोमोन सापळे 5/एकर, BT कापूस वापरा'},
  {'name': 'Pink Bollworm', 'marathiName': 'गुलाबी बोंड अळी', 'crops': 'Cotton (BT cotton also affected)', 'symptoms': 'Rosetted flowers, damaged bolls, pink larvae inside', 'control': 'Timely sowing, destroy crop residues, pheromone traps', 'marathiControl': 'लवकर पेरणी करा, पीक अवशेष नष्ट करा, फेरोमोन सापळे लावा'},
  {'name': 'Fall Armyworm', 'marathiName': 'लष्करी अळी (फॉल आर्मीवर्म)', 'crops': 'Maize, Jowar, Bajra, Rice', 'symptoms': 'Ragged feeding in leaf whorl, windowing effect', 'control': 'Emamectin Benzoate 5% SG, Spinetoram, Sand+Lime in whorl', 'marathiControl': 'इमामेक्टिन बेंझोएट फवारा, भोवऱ्यात वाळू+चुना टाका'},
  {'name': 'Fruit Fly', 'marathiName': 'फळमाशी', 'crops': 'Mango, Guava, Bitter Gourd, Cucumber', 'symptoms': 'Puncture marks on fruits, maggots inside, fruit rot', 'control': 'Methyl Eugenol traps, Bait spray (Malathion+Jaggery), early harvest', 'marathiControl': 'मिथाइल युजिनॉल सापळे लावा, गूळ+मॅलाथिऑन आमिष फवारा'},
  {'name': 'White Grub', 'marathiName': 'पांढरी अळी (हुमणी)', 'crops': 'Sugarcane, Groundnut, Soybean', 'symptoms': 'Yellowing, wilting, root damage, plants pulled easily', 'control': 'Metarhizium, Chlorpyrifos soil drench, light trap for adults', 'marathiControl': 'मेटाऱ्हिझीयम 2.5 किलो/एकर, क्लोरपायरीफॉस जमिनीत, प्रकाश सापळे'},
  {'name': 'Aphids (Mava)', 'marathiName': 'मावा (ऍफिड्स)', 'crops': 'Mustard, Wheat, Cotton, Vegetables', 'symptoms': 'Curling of leaves, sticky honeydew, sooty mold, stunted growth', 'control': 'Imidacloprid, Neem oil, Ladybird beetle (biocontrol)', 'marathiControl': 'इमिडाक्लोप्रिड 0.5 मिली/लिटर फवारा, कडुनिंबाचे तेल, लेडीबर्ड बीटल सोडा'},
  {'name': 'Stem Borer', 'marathiName': 'खोड किडा', 'crops': 'Rice, Sugarcane, Maize', 'symptoms': 'Dead hearts in vegetative stage, white earheads', 'control': 'Cartap Hydrochloride, Trichogramma egg parasitoid, clip tips', 'marathiControl': 'कार्टॅप हायड्रोक्लोराइड, ट्रायकोग्रामा अंडी सोडा, पानांची टोके कापा'},
  {'name': 'Thrips', 'marathiName': 'थ्रिप्स (फुलकिडे)', 'crops': 'Onion, Chili, Grapes, Cotton', 'symptoms': 'Silver streaks on leaves, distorted growth, scarring on fruits', 'control': 'Fipronil 5 SC, Spinosad, Blue sticky traps', 'marathiControl': 'फिप्रोनिल 1 मिली/लिटर फवारा, स्पिनोसॅड, निळे चिकट सापळे लावा'},
];
