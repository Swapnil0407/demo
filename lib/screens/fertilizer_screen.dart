/// Fertilizer Guide screen with NPK, organic, and micronutrient details
library;

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _fertilizerImages = {
  // Chemical
  'Urea (46-0-0)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/Urea.JPG/320px-Urea.JPG',
  'DAP (18-46-0)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Superphosphate.JPG/320px-Superphosphate.JPG',
  'MOP (0-0-60)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9f/Sylvinite.jpg/320px-Sylvinite.jpg',
  'SSP (0-16-0)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/08/Calcium_sulfate.jpg/320px-Calcium_sulfate.jpg',
  'NPK Complex (10-26-26)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/NPK_fertilizer.jpg/320px-NPK_fertilizer.jpg',
  'Ammonium Sulphate (20-0-0)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0a/Ammoniumsulfat.jpg/320px-Ammoniumsulfat.jpg',
  // Organic
  'FYM (Farm Yard Manure)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1f/Cow_dung_cakes.jpg/320px-Cow_dung_cakes.jpg',
  'Vermicompost': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c8/Vermicompost.jpg/320px-Vermicompost.jpg',
  'Neem Cake': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f4/Neem_%28Azadirachta_indica%29_in_Hyderabad_W_IMG_6976.jpg/320px-Neem_%28Azadirachta_indica%29_in_Hyderabad_W_IMG_6976.jpg',
  'Jeevamrut': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/50/Cow_dung.jpg/320px-Cow_dung.jpg',
  'Green Manure (Dhaincha)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Sesbania_sesban.jpg/320px-Sesbania_sesban.jpg',
  'Bio-fertilizer (PSB)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/32/Root_nodules.JPG/320px-Root_nodules.JPG',
  // Micronutrients
  'Zinc Sulphate (ZnSO4)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/af/Zinc_sulfate.jpg/320px-Zinc_sulfate.jpg',
  'Ferrous Sulphate (FeSO4)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/17/Iron%28II%29-sulfate-heptahydrate-sample.jpg/320px-Iron%28II%29-sulfate-heptahydrate-sample.jpg',
  'Borax / Boron': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/Borax_crystals.jpg/320px-Borax_crystals.jpg',
  'Manganese Sulphate': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a5/Manganese_sulfate.jpg/320px-Manganese_sulfate.jpg',
  'Calcium Nitrate': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a0/Calcium_nitrate.jpg/320px-Calcium_nitrate.jpg',
  'Multi-Micronutrient Mix': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/NPK_fertilizer.jpg/320px-NPK_fertilizer.jpg',
};

class FertilizerScreen extends StatelessWidget {
  const FertilizerScreen({super.key});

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
                title: const Text('Fertilizer Guide / खत मार्गदर्शक'),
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
                  Tab(text: 'Organic'),
                  Tab(text: 'Micro-nutrients'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildList(_chemicalFertilizers, Colors.blue),
              _buildList(_organicFertilizers, Colors.green),
              _buildList(_micronutrients, Colors.purple),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, Color accent) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final f = items[index];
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
                        color: accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: NetworkImageBox(
                        imageUrl: _fertilizerImages[f['name']] ?? '',
                        width: 40,
                        height: 40,
                        borderRadius: 8,
                        fallbackIcon: Icons.science_rounded,
                        fallbackColor: accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f['name'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(f['marathiName'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(f['description'], style: const TextStyle(fontSize: 13, height: 1.4)),
                if (f['marathiDesc'] != null) ...[
                  const SizedBox(height: 4),
                  Text(f['marathiDesc'], style: TextStyle(fontSize: 12, color: Colors.green.shade800)),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (f['npk'] != null) _chip('NPK: ${f['npk']}', Colors.teal),
                    if (f['dose'] != null) _chip('Dose: ${f['dose']}', Colors.blue),
                    _chip('Price: ${f['price']}', Colors.orange),
                    if (f['timing'] != null) _chip(f['timing'], Colors.deepPurple),
                  ],
                ),
                if (f['crops'] != null) ...[
                  const SizedBox(height: 6),
                  Text('Best for: ${f['crops']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                ],
              ],
            ),
          ),
        );
      },
    );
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

final List<Map<String, dynamic>> _chemicalFertilizers = [
  {'name': 'Urea (46-0-0)', 'marathiName': 'युरिया', 'npk': '46-0-0', 'description': 'Most widely used nitrogen fertilizer in India. White granular, water-soluble. Provides 46% nitrogen for vegetative growth. Apply in 2-3 split doses.', 'marathiDesc': 'सर्वाधिक वापरले जाणारे नत्र खत. 46% नत्र. 2-3 टप्प्यांत विभागून द्या. पाण्यात विद्राव्य.', 'dose': '50-100 kg/acre', 'price': '₹266/45 kg bag (subsidized)', 'timing': 'Split: Basal + 30 DAS + 60 DAS', 'crops': 'All crops - Wheat, Rice, Maize, Sugarcane'},
  {'name': 'DAP (18-46-0)', 'marathiName': 'डीएपी (डाय अमोनियम फॉस्फेट)', 'npk': '18-46-0', 'description': 'Di-Ammonium Phosphate with 18% nitrogen and 46% phosphorus. Brown granular. Essential for root development and flowering. Applied as basal dose.', 'marathiDesc': 'मूळ विकास आणि फुलोरासाठी आवश्यक. 18% नत्र + 46% स्फुरद. पेरणीवेळी बेसल डोस म्हणून द्या.', 'dose': '40-50 kg/acre', 'price': '₹1350/50 kg bag', 'timing': 'Basal (at sowing)', 'crops': 'All crops esp. Wheat, Rice, Pulses'},
  {'name': 'MOP (0-0-60)', 'marathiName': 'एमओपी (म्युरेट ऑफ पोटॅश)', 'npk': '0-0-60', 'description': 'Muriate of Potash with 60% potassium. Red/pink crystals. Improves disease resistance, water regulation, and grain quality. Essential for fruits and tuber crops.', 'marathiDesc': '60% पालाश. रोग प्रतिकारशक्ती, पाणी नियमन आणि दाण्याची गुणवत्ता सुधारतो. फळे, कंदपिकांसाठी आवश्यक.', 'dose': '20-40 kg/acre', 'price': '₹850-1000/50 kg', 'timing': 'Basal or split', 'crops': 'Potato, Banana, Sugarcane, Fruits'},
  {'name': 'SSP (0-16-0)', 'marathiName': 'एसएसपी (सिंगल सुपर फॉस्फेट)', 'npk': '0-16-0 + 11% S', 'description': 'Single Super Phosphate with 16% phosphorus + 11% sulfur + 21% calcium. Cheapest P source. Also supplies sulfur which DAP does not.', 'marathiDesc': '16% स्फुरद + 11% गंधक + 21% कॅल्शियम. सर्वात स्वस्त स्फुरद स्रोत. DAP मध्ये नसलेले गंधक पुरवतो.', 'dose': '50-100 kg/acre', 'price': '₹400-500/50 kg', 'timing': 'Basal (at sowing)', 'crops': 'Groundnut, Mustard, Cotton, Pulses'},
  {'name': 'NPK Complex (10-26-26)', 'marathiName': 'एनपीके कॉम्प्लेक्स', 'npk': '10-26-26', 'description': 'Balanced complex fertilizer providing N, P, K in one application. Used as basal dose for balanced nutrition. Various grades: 12-32-16, 10-26-26, 20-20-0-13.', 'marathiDesc': 'एकाच वापरात N, P, K पुरवणारे संतुलित मिश्र खत. संतुलित पोषणासाठी बेसल डोस.', 'dose': '40-50 kg/acre', 'price': '₹1200-1500/50 kg', 'timing': 'Basal', 'crops': 'Cotton, Soybean, Vegetables'},
  {'name': 'Ammonium Sulphate (20-0-0)', 'marathiName': 'अमोनियम सल्फेट', 'npk': '20-0-0 + 24% S', 'description': '20% nitrogen + 24% sulfur. Ideal for sulfur-deficient soils. Suitable for oilseeds and pulses which need sulfur. Acidifying fertilizer.', 'marathiDesc': '20% नत्र + 24% गंधक. गंधक कमतरतेच्या जमिनीसाठी. तेलबिया आणि कडधान्यासाठी योग्य.', 'dose': '40-60 kg/acre', 'price': '₹700-900/50 kg', 'timing': 'Basal or top dress', 'crops': 'Mustard, Soybean, Groundnut, Onion'},
];

final List<Map<String, dynamic>> _organicFertilizers = [
  {'name': 'FYM (Farm Yard Manure)', 'marathiName': 'शेणखत (एफवायएम)', 'description': 'Decomposed mixture of cattle dung, urine, and bedding material. Improves soil structure, water retention, and microbial activity. Contains 0.5% N, 0.2% P, 0.5% K.', 'marathiDesc': 'गाईचे शेण, मूत्र यांचे कुजलेले मिश्रण. जमिनीची रचना, पाणी धरून ठेवण्याची क्षमता सुधारते. 0.5% N, 0.2% P, 0.5% K.', 'dose': '4-5 tonnes/acre', 'price': '₹500-1000/tonne', 'timing': '15-20 days before sowing', 'crops': 'All crops'},
  {'name': 'Vermicompost', 'marathiName': 'गांडूळ खत', 'description': 'Earthworm-processed organic manure. Rich in NPK, micronutrients, and beneficial microbes. 5x richer than FYM. Contains growth hormones.', 'marathiDesc': 'गांडुळांनी प्रक्रिया केलेले सेंद्रिय खत. NPK, सूक्ष्म अन्नद्रव्ये, उपयुक्त सूक्ष्मजीवांनी समृद्ध. शेणखताच्या 5 पट श्रीमंत.', 'dose': '1-2 tonnes/acre', 'price': '₹6-10/kg', 'timing': 'At sowing / planting', 'crops': 'Vegetables, Fruits, Flowers'},
  {'name': 'Neem Cake', 'marathiName': 'निंबोळी पेंड', 'description': 'Residue after neem oil extraction. Acts as fertilizer + pest repellent. Rich in N (4-5%). Controls nematodes, white grubs, and termites.', 'marathiDesc': 'कडुनिंबापासून तेल काढल्यानंतरचा अवशेष. खत + कीटकनिवारक. 4-5% नत्र. सूत्रकृमी, हुमणी, वाळवी नियंत्रण.', 'dose': '100-200 kg/acre', 'price': '₹15-25/kg', 'timing': 'At sowing', 'crops': 'All crops, esp. Sugarcane, Banana'},
  {'name': 'Jeevamrut', 'marathiName': 'जीवामृत', 'description': 'Fermented preparation of cow dung + urine + jaggery + gram flour + soil. Core of ZBNF (Zero Budget Natural Farming). Boosts soil biology.', 'marathiDesc': 'शेण + गोमूत्र + गूळ + बेसन + माती यांचे आंबवलेले मिश्रण. ZBNF चा मुख्य घटक. जमिनीतील जैवविविधता वाढवतो.', 'dose': '200 L/acre/month', 'price': '₹20-30/L (homemade)', 'timing': 'Monthly through drip/drenching', 'crops': 'All crops'},
  {'name': 'Green Manure (Dhaincha)', 'marathiName': 'हिरवळीचे खत (ताग/धैंचा)', 'description': 'Leguminous crops (Dhaincha, Sunhemp) grown and ploughed into soil before sowing main crop. Fixes 40-60 kg N/acre and improves soil organic carbon.', 'marathiDesc': 'शेंगवर्गीय पिके (ताग, धैंचा) पेरून मुख्य पेरणीपूर्वी जमिनीत गाडणे. 40-60 किलो N/एकर बांधतो. सेंद्रिय कार्बन वाढवतो.', 'dose': 'Sow 8-10 kg seed/acre', 'price': '₹100-150/kg seed', 'timing': '45-60 days before main crop', 'crops': 'Before Rice, Wheat, Vegetables'},
  {'name': 'Bio-fertilizer (PSB)', 'marathiName': 'जैविक खत (स्फुरद विरघळवणारे जीवाणू)', 'description': 'Phosphate Solubilizing Bacteria that makes soil phosphorus available to plants. Reduces P fertilizer need by 25-30%. Also includes Rhizobium, Azotobacter.', 'marathiDesc': 'जमिनीतील स्फुरद वनस्पतींना उपलब्ध करणारे जीवाणू. P खताची गरज 25-30% कमी. रायझोबियम, ऍझोटोबॅक्टर समाविष्ट.', 'dose': '2-4 kg/acre (soil) or 250 g/acre (seed)', 'price': '₹50-100/kg', 'timing': 'With seed or in soil', 'crops': 'Pulses (Rhizobium), All crops (PSB, Azotobacter)'},
];

final List<Map<String, dynamic>> _micronutrients = [
  {'name': 'Zinc Sulphate (ZnSO4)', 'marathiName': 'झिंक सल्फेट (जस्त)', 'description': 'Most deficient micronutrient in Indian soils (49% deficient). Essential for rice, wheat, maize. Deficiency: white/yellow stripes on leaves.', 'marathiDesc': 'भारतीय जमिनीत सर्वात कमतर सूक्ष्म अन्नद्रव्य (49% जमिनी कमतर). तांदूळ, गहू, मक्यासाठी आवश्यक.', 'dose': '10 kg/acre (soil) or 5g/L (foliar)', 'price': '₹60-80/kg'},
  {'name': 'Ferrous Sulphate (FeSO4)', 'marathiName': 'फेरस सल्फेट (लोह)', 'description': 'Iron supplement for alkaline soils. Deficiency common in groundnut, soybean, rice. Symptoms: interveinal chlorosis (yellow leaves, green veins).', 'marathiDesc': 'क्षारीय जमिनीसाठी लोह पूरक. भुईमूग, सोयाबीन, तांदळात कमतरता. लक्षणे: शिरांमधील पिवळेपणा.', 'dose': '10 kg/acre (soil) or 5g/L (foliar)', 'price': '₹40-60/kg'},
  {'name': 'Borax / Boron', 'marathiName': 'बोरॅक्स (बोरॉन)', 'description': 'Essential for flower and fruit development. Deficiency causes hollow stem in cauliflower, cracking in fruits. Important for cotton, sunflower, vegetables.', 'marathiDesc': 'फूल आणि फळ विकासासाठी आवश्यक. फ्लॉवरमध्ये पोकळ खोड, फळांना तडे. कापूस, सूर्यफूल, भाजीपाल्यासाठी.', 'dose': '2-4 kg/acre (soil) or 2g/L (foliar)', 'price': '₹80-120/kg'},
  {'name': 'Manganese Sulphate', 'marathiName': 'मँगनीज सल्फेट', 'description': 'Important for photosynthesis and enzyme activation. Deficiency in alkaline and calcareous soils. Symptoms: interveinal chlorosis similar to iron deficiency.', 'marathiDesc': 'प्रकाशसंश्लेषण आणि एन्झाइम सक्रियतेसाठी महत्त्वाचे. क्षारीय आणि चुनखडी जमिनीत कमतरता.', 'dose': '5-8 kg/acre (soil) or 2.5g/L (foliar)', 'price': '₹60-80/kg'},
  {'name': 'Calcium Nitrate', 'marathiName': 'कॅल्शियम नायट्रेट', 'description': 'Water-soluble calcium + nitrogen fertilizer. Prevents blossom end rot in tomato, tip burn in lettuce. Ideal for drip fertigation.', 'marathiDesc': 'पाण्यात विरघळणारे कॅल्शियम + नत्र खत. टोमॅटोमधील फळ कुजणे टाळतो. ठिबक फर्टिगेशनसाठी उत्तम.', 'dose': '5-10 kg/acre (fertigation)', 'price': '₹50-80/kg'},
  {'name': 'Multi-Micronutrient Mix', 'marathiName': 'सूक्ष्म अन्नद्रव्य मिश्रण', 'description': 'Grade-wise micronutrient mixture (Zn, Fe, Mn, Cu, B, Mo) customized for different soil types. IFFCO and state agri dept recommend specific grades.', 'marathiDesc': 'विविध मातीसाठी Zn, Fe, Mn, Cu, B, Mo सूक्ष्म अन्नद्रव्यांचे मिश्रण. IFFCO आणि कृषी विभागाच्या शिफारशीनुसार.', 'dose': '10-12.5 kg/acre', 'price': '₹150-250/kg'},
];
