/// Agricultural Equipment & Farm Tools screen with detailed info
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _equipmentImages = {
  'Tractor': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/Mahindra_265_DI_tractor.jpg/320px-Mahindra_265_DI_tractor.jpg',
  'Rotavator': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/56/Rotavator_at_work.jpg/320px-Rotavator_at_work.jpg',
  'Seed Drill': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e2/Seed_drill_-_Jethro_Tull.jpg/320px-Seed_drill_-_Jethro_Tull.jpg',
  'Power Sprayer': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2c/Crop_sprayer.jpg/320px-Crop_sprayer.jpg',
  'Cultivator': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d3/Cultivator.JPG/320px-Cultivator.JPG',
  'Thresher': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/Threshing_machine_1881.jpg/320px-Threshing_machine_1881.jpg',
  'Drip Irrigation Kit': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/Drip_irrigation.jpg/320px-Drip_irrigation.jpg',
  'Power Tiller': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c5/Power_tiller_at_Peravoor.jpg/320px-Power_tiller_at_Peravoor.jpg',
  'Combine Harvester': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6e/Claas_Lexion_570_Montana.jpg/320px-Claas_Lexion_570_Montana.jpg',
  'Plough (MB Plough)': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e4/Plough_in_Bali.jpg/320px-Plough_in_Bali.jpg',
  'Solar Pump': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/52/Solar_powered_water_pump.jpg/320px-Solar_powered_water_pump.jpg',
  'Drone Sprayer': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/49/Agricultural_drone.jpg/320px-Agricultural_drone.jpg',
  'Chaff Cutter': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/15/Chaff_cutter.jpg/320px-Chaff_cutter.jpg',
  'Sprinkler System': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e7/Sprinkler_irrigation_%28Slovakia%29.jpg/320px-Sprinkler_irrigation_%28Slovakia%29.jpg',
  'Weighing Scale': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Balance_%C3%A0_tabac.jpg/320px-Balance_%C3%A0_tabac.jpg',
};

class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({super.key});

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
              title: const Text('Farm Equipment'),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tabs
                  Text('शेती उपकरणे / Agricultural Equipment',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.green.shade800,
                          )).animate().fadeIn(),
                  const SizedBox(height: 4),
                  Text('Essential tools for modern Indian farming',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = _equipmentList[index];
                return AnimatedCard(
                  index: index,
                  onTap: () => _showDetail(context, item),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(14),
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
                        NetworkImageBox(
                          imageUrl: _equipmentImages[item.name] ?? '',
                          fallbackIcon: item.icon,
                          fallbackColor: item.color,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600, fontSize: 15)),
                              Text(item.marathiName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: Colors.green.shade700, fontSize: 12)),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _buildChip(item.category, Colors.blueGrey),
                                  _buildChip(item.priceRange, Colors.orange),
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
              childCount: _equipmentList.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }

  void _showDetail(BuildContext context, _EquipmentItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _EquipmentDetailScreen(item: item)),
    );
  }
}

class _EquipmentItem {
  final String name;
  final String marathiName;
  final String hindiName;
  final String category;
  final String description;
  final String marathiDescription;
  final String priceRange;
  final String powerSource;
  final String idealFor;
  final List<String> features;
  final List<String> brands;
  final List<String> marathiTips;
  final String subsidy;
  final IconData icon;
  final Color color;

  const _EquipmentItem({
    required this.name,
    required this.marathiName,
    required this.hindiName,
    required this.category,
    required this.description,
    required this.marathiDescription,
    required this.priceRange,
    required this.powerSource,
    required this.idealFor,
    required this.features,
    required this.brands,
    required this.marathiTips,
    required this.subsidy,
    required this.icon,
    required this.color,
  });
}

final List<_EquipmentItem> _equipmentList = [
  _EquipmentItem(
    name: 'Tractor',
    marathiName: 'ट्रॅक्टर',
    hindiName: 'ट्रैक्टर',
    category: 'Primary',
    description:
        'The most essential farm machine used for ploughing, tilling, sowing, and hauling. Available from 15 HP to 75+ HP for different farm sizes. Modern tractors come with power steering, hydraulic lift, and PTO (Power Take Off).',
    marathiDescription:
        'शेतीतील सर्वात महत्त्वाचे यंत्र. नांगरणी, पेरणी, मळणी, वाहतूक यासाठी वापरले जाते. लहान शेतासाठी 15-20 HP आणि मोठ्या शेतासाठी 50-75 HP ट्रॅक्टर उपलब्ध आहेत.',
    priceRange: '₹3-12 Lakh',
    powerSource: 'Diesel Engine (15-75+ HP)',
    idealFor: 'All farm sizes (2+ acres)',
    features: [
      'Power Take Off (PTO) for attachments',
      'Hydraulic lift system (1000-2000 kg)',
      'Power steering for easy maneuverability',
      '4WD available for tough terrain',
      'Multi-speed gearbox (8-12 forward gears)',
      'Compatible with 40+ implements',
    ],
    brands: ['Mahindra', 'Sonalika', 'TAFE', 'John Deere', 'Swaraj', 'New Holland'],
    marathiTips: [
      'PM किसान ट्रॅक्टर योजनेत 20-50% सबसिडी उपलब्ध',
      'दररोज ऑइल व पाणी तपासा',
      'PTO शाफ्ट नेहमी सुरक्षित ठेवा',
    ],
    subsidy: 'PM Kisan Tractor Yojana: 20-50% subsidy',
    icon: Icons.agriculture_rounded,
    color: Colors.green,
  ),
  _EquipmentItem(
    name: 'Rotavator',
    marathiName: 'रोटाव्हेटर',
    hindiName: 'रोटावेटर',
    category: 'Tillage',
    description:
        'A tractor-mounted implement with rotating blades that breaks soil clods, mixes crop residues, and prepares seedbed in a single pass. Saves 30-40% time compared to conventional ploughing.',
    marathiDescription:
        'ट्रॅक्टरला जोडून जमीन मशागत करणारे उपकरण. फिरत्या ब्लेड्सने मातीचे ढेकळ फोडते, पीक अवशेष मिसळते. पारंपरिक नांगरणीच्या तुलनेत ३०-४०% वेळ वाचवतो.',
    priceRange: '₹60K-1.5 Lakh',
    powerSource: 'Tractor PTO driven (35+ HP)',
    idealFor: 'Seedbed preparation, stubble mixing',
    features: [
      'Working width: 5-7 feet',
      'L-shaped or C-shaped blades',
      '36-42 blades for fine tilling',
      'Adjustable depth control',
      'Saves fuel and time vs multiple passes',
      'Works in wet and dry conditions',
    ],
    brands: ['Shaktiman', 'Mahindra', 'Fieldking', 'Lemken', 'Maschio'],
    marathiTips: [
      'ब्लेड्स दर 100 तासांनी तपासा व बदला',
      'ओल्या जमिनीत न वापरणे चांगले',
      'योग्य RPM ठेवा (210-240 RPM)',
    ],
    subsidy: 'SMAM scheme: 40-50% subsidy for SC/ST',
    icon: Icons.rotate_right_rounded,
    color: Colors.brown,
  ),
  _EquipmentItem(
    name: 'Seed Drill',
    marathiName: 'पेरणी यंत्र (बियाणे ड्रिल)',
    hindiName: 'बीज ड्रिल',
    category: 'Sowing',
    description:
        'Precision sowing machine that places seeds at uniform depth and spacing. Reduces seed wastage by 15-20% and ensures uniform plant population. Available as tractor-drawn or bullock-drawn models.',
    marathiDescription:
        'बियाणे एकसमान खोली आणि अंतरावर पेरणारे यंत्र. बियाण्याचा अपव्यय 15-20% कमी होतो. ट्रॅक्टर किंवा बैलजोडी चलित दोन्ही प्रकार उपलब्ध.',
    priceRange: '₹15K-80K',
    powerSource: 'Tractor PTO / Bullock drawn',
    idealFor: 'Row crops: Wheat, Soybean, Pulses',
    features: [
      '9 to 13 row capacity',
      'Adjustable seed rate mechanism',
      'Fertilizer placement attachment',
      'Spring-loaded furrow openers',
      'Seed box capacity: 40-60 kg',
      'Zero-till seed drill available',
    ],
    brands: ['ISRO Agri', 'Fieldking', 'Landforce', 'Dasmesh', 'KS Agrotech'],
    marathiTips: [
      'पेरणीपूर्वी बियाणे प्रक्रिया (बीजप्रक्रिया) करा',
      'पेरणी खोली 3-5 सेमी ठेवा',
      'शून्य मशागत (Zero Till) ड्रिल वापरल्यास पाणी बचत होते',
    ],
    subsidy: 'SMAM: up to 50% subsidy',
    icon: Icons.grass_rounded,
    color: Colors.teal,
  ),
  _EquipmentItem(
    name: 'Power Sprayer',
    marathiName: 'पावर फवारणी पंप',
    hindiName: 'पावर स्प्रेयर',
    category: 'Spraying',
    description:
        'High-pressure spraying machine for applying pesticides, herbicides, and liquid fertilizers. Battery-operated, petrol, or tractor-mounted. Covers 1-2 acres/hour depending on type.',
    marathiDescription:
        'कीटकनाशके, तणनाशके, द्रव खते फवारण्यासाठी उच्च-दाब फवारणी यंत्र. बॅटरीवर चालणारे, पेट्रोल, किंवा ट्रॅक्टर माउंटेड प्रकार उपलब्ध.',
    priceRange: '₹3K-50K',
    powerSource: 'Battery / Petrol / Tractor PTO',
    idealFor: 'Pest control on all crops',
    features: [
      'Tank capacity: 16-200 litres',
      'Pressure: 15-25 kg/cm²',
      'Multiple nozzle options',
      'Adjustable spray pattern (cone, fan, mist)',
      'Battery sprayer: 5+ hours runtime',
      'Boom sprayer covers 6-12 m width',
    ],
    brands: ['Aspee', 'Neptune', 'KisanKraft', 'Honda', 'Birla'],
    marathiTips: [
      'फवारणी सकाळी किंवा संध्याकाळी करा',
      'वाऱ्याच्या विरुद्ध दिशेने फवारणी टाळा',
      'फवारणीनंतर यंत्र स्वच्छ पाण्याने धुवा',
    ],
    subsidy: 'SMAM: 50% subsidy for small farmers',
    icon: Icons.shower_rounded,
    color: Colors.blue,
  ),
  _EquipmentItem(
    name: 'Cultivator',
    marathiName: 'कल्टिव्हेटर (वखरणी यंत्र)',
    hindiName: 'कल्टीवेटर',
    category: 'Tillage',
    description:
        'Secondary tillage implement used for loosening soil, uprooting weeds, and mixing fertilizers. Spring-loaded tines penetrate hard soil effectively. Used before sowing.',
    marathiDescription:
        'जमीन भुसभुशीत करणे, तण उपटणे आणि खत मिसळण्यासाठी दुय्यम मशागत उपकरण. स्प्रिंग-लोडेड टायन्स कडक जमिनीत प्रभावीपणे काम करतात.',
    priceRange: '₹15K-60K',
    powerSource: 'Tractor drawn (35+ HP)',
    idealFor: 'Pre-sowing preparation, weed control',
    features: [
      '7, 9, 11, or 13 tynes available',
      'Reversible shovels for longer life',
      'Spring-loaded for rocky terrain',
      'Working depth: 6-8 inches',
      'Working width: 5-9 feet',
      'Rigid and spring type options',
    ],
    brands: ['Fieldking', 'Lemken', 'Mahindra', 'John Deere', 'Shaktiman'],
    marathiTips: [
      'दर हंगामात शोव्हल्स तपासा व बदला',
      'कठीण जमिनीसाठी स्प्रिंग टाईप वापरा',
      'वखरणी दोन दिशेने (क्रॉस) करा',
    ],
    subsidy: 'SMAM: 40% subsidy',
    icon: Icons.handyman_rounded,
    color: Colors.deepOrange,
  ),
  _EquipmentItem(
    name: 'Thresher',
    marathiName: 'मळणी यंत्र',
    hindiName: 'थ्रेशर',
    category: 'Harvesting',
    description:
        'Post-harvest machine that separates grain from stalks and husks. Multi-crop threshers handle wheat, rice, soybean, maize. Capacity: 800-1500 kg/hour.',
    marathiDescription:
        'कापणीनंतर पिकातून दाणे वेगळे करणारे यंत्र. बहुपीक मळणी यंत्र गहू, तांदूळ, सोयाबीन, मका या पिकांसाठी वापरता येतो. क्षमता: 800-1500 किलो/तास.',
    priceRange: '₹40K-2 Lakh',
    powerSource: 'Tractor PTO / Electric Motor',
    idealFor: 'Wheat, Rice, Soybean, Maize',
    features: [
      'Multi-crop capability',
      'Output: 800-1500 kg/hour',
      'Grain cleaning sieve included',
      'Straw blower for fodder',
      'Low grain breakage (<2%)',
      'Axial flow and spike tooth types',
    ],
    brands: ['Rajkumar', 'Dasmesh', 'Amar', 'Vidhata', 'Kartar'],
    marathiTips: [
      'मळणीपूर्वी पीक चांगले वाळवा',
      'RPM योग्य ठेवा - अधिक RPM ला दाणे फुटतात',
      'बेल्ट नियमितपणे तपासा',
    ],
    subsidy: 'SMAM: up to 50% for SC/ST/Women',
    icon: Icons.grain_rounded,
    color: Colors.amber,
  ),
  _EquipmentItem(
    name: 'Drip Irrigation Kit',
    marathiName: 'ठिबक सिंचन संच',
    hindiName: 'ड्रिप सिंचन सेट',
    category: 'Irrigation',
    description:
        'Water-efficient irrigation system delivering water directly to plant roots through emitters. Saves 30-60% water. Essential for sugarcane, cotton, vegetables, and orchards.',
    marathiDescription:
        'पाणी-कार्यक्षम सिंचन प्रणाली जी एमिटर्सद्वारे थेट मुळांना पाणी पुरवते. 30-60% पाणी बचत. ऊस, कापूस, भाजीपाला आणि फळबागांसाठी आवश्यक.',
    priceRange: '₹15K-80K/acre',
    powerSource: 'Pump operated (1-5 HP)',
    idealFor: 'Sugarcane, Cotton, Vegetables, Orchards',
    features: [
      'Inline or online dripper options',
      'Flow rate: 2-8 litres/hour per emitter',
      'UV-stabilized pipes (5+ year life)',
      'Fertigation (fertilizer injection) possible',
      'Automated timer control available',
      'Sub-surface drip for perennial crops',
    ],
    brands: ['Jain Irrigation', 'Netafim', 'Finolex', 'Captain', 'EPC'],
    marathiTips: [
      'PMKSY योजनेत 55-100% सबसिडी उपलब्ध',
      'फिल्टर दर आठवड्याला स्वच्छ करा',
      'फर्टिगेशनद्वारे विद्राव्य खत द्या',
    ],
    subsidy: 'PMKSY: 55% (General), 100% (SC/ST)',
    icon: Icons.water_drop_rounded,
    color: Colors.cyan,
  ),
  _EquipmentItem(
    name: 'Power Tiller',
    marathiName: 'पावर टिलर',
    hindiName: 'पावर टिलर',
    category: 'Primary',
    description:
        'Walk-behind or ride-on machine for small land holdings (1-5 acres). Performs ploughing, puddling (rice), and transport. Affordable alternative to tractors for marginal farmers.',
    marathiDescription:
        'लहान शेतीसाठी (1-5 एकर) चालून वापरणारे यंत्र. नांगरणी, चिखलणी (भातशेती) आणि वाहतुकीसाठी वापरले जाते. सीमांत शेतकऱ्यांसाठी ट्रॅक्टरला परवडणारा पर्याय.',
    priceRange: '₹1-3 Lakh',
    powerSource: 'Diesel Engine (8-15 HP)',
    idealFor: 'Small farms, terrace farming, rice paddies',
    features: [
      '8-15 HP diesel engine',
      'Rotary tilling + transport',
      'Low fuel consumption (1-2 L/hr)',
      'Easy maneuverability in small plots',
      'Rice puddling cage wheel option',
      'Multiple attachments: trailer, plough, ridger',
    ],
    brands: ['VST Tillers', 'Honda', 'KisanKraft', 'Kamco', 'Mahindra'],
    marathiTips: [
      'छोट्या शेतकऱ्यांसाठी सरकारी अनुदान घ्या',
      'ऑइल दर 50 तासांनी बदला',
      'ब्लेड्स दर हंगामात तपासा',
    ],
    subsidy: 'SMAM: up to 50% for small/marginal',
    icon: Icons.precision_manufacturing_rounded,
    color: Colors.indigo,
  ),
  _EquipmentItem(
    name: 'Combine Harvester',
    marathiName: 'कम्बाइन हार्वेस्टर',
    hindiName: 'कंबाइन हार्वेस्टर',
    category: 'Harvesting',
    description:
        'All-in-one machine that reaps, threshes, and cleans grain in a single operation. Most used for wheat and rice. Harvests 1 acre in 20-30 minutes. Available on rental basis.',
    marathiDescription:
        'एकाच वेळी कापणी, मळणी आणि दाणे स्वच्छ करणारे यंत्र. गहू आणि तांदळासाठी सर्वाधिक वापर. 1 एकर 20-30 मिनिटांत कापणी. भाड्यानेही उपलब्ध.',
    priceRange: '₹15-30 Lakh',
    powerSource: 'Self-propelled (65-110 HP)',
    idealFor: 'Wheat, Rice, Soybean (large farms)',
    features: [
      'Harvesting capacity: 1 acre in 20-30 min',
      'Cutting width: 8-14 feet',
      'Grain tank: 500-1500 kg',
      'GPS-guided models available',
      'Straw management system (SMS)',
      'Air-conditioned cabin in premium models',
    ],
    brands: ['Kartar', 'Dasmesh', 'Preet', 'John Deere', 'Claas'],
    marathiTips: [
      'भाड्याने घेतल्यास ₹1500-2500/एकर खर्च',
      'पीक 14% आर्द्रतेवर कापणी करा',
      'Custom Hiring Centre (CHC) मधून उपलब्ध',
    ],
    subsidy: 'SMAM/CHC: Subsidy for FPOs/Cooperatives',
    icon: Icons.agriculture_rounded,
    color: Colors.red,
  ),
  _EquipmentItem(
    name: 'Plough (MB Plough)',
    marathiName: 'नांगर (एमबी नांगर)',
    hindiName: 'हल (एमबी प्लाऊ)',
    category: 'Tillage',
    description:
        'Mould Board (MB) plough is used for primary tillage - turning over and inverting the soil. Effective for burying crop residues and weeds. Available as 2, 3, or 4 bottom models.',
    marathiDescription:
        'मोल्ड बोर्ड नांगर प्राथमिक मशागतीसाठी वापरला जातो - माती उलटवणे. पीक अवशेष आणि तण पुरणे प्रभावी. 2, 3 किंवा 4 फाळी मॉडेल उपलब्ध.',
    priceRange: '₹10K-40K',
    powerSource: 'Tractor drawn (35+ HP)',
    idealFor: 'Primary tillage, stubble burial',
    features: [
      '2, 3, or 4 bottom options',
      'Working depth: 8-12 inches',
      'Inverts soil 180 degrees',
      'Buries weeds and crop residues',
      'Hydraulic reversible models available',
      'Heavy-duty steel construction',
    ],
    brands: ['Lemken', 'Fieldking', 'Mahindra', 'John Deere', 'Kverneland'],
    marathiTips: [
      'दर 2-3 वर्षांनी खोल नांगरणी करा',
      'ओल्या जमिनीत नांगर टाळा - माती चिकटते',
      'शेअर (फाळ) धारदार ठेवा',
    ],
    subsidy: 'SMAM: 40% subsidy',
    icon: Icons.terrain_rounded,
    color: Colors.brown,
  ),
  _EquipmentItem(
    name: 'Solar Pump',
    marathiName: 'सौर ऊर्जा पंप',
    hindiName: 'सोलर पंप',
    category: 'Irrigation',
    description:
        'Solar-powered water pump for irrigation. Eliminates electricity bills. Available in 1-10 HP. Government offers heavy subsidies under PM KUSUM scheme.',
    marathiDescription:
        'सौर ऊर्जेवर चालणारा सिंचन पंप. वीज बिल शून्य. 1-10 HP मध्ये उपलब्ध. PM कुसुम योजनेत 60-90% सबसिडी. अतिरिक्त वीज ग्रिडला विकता येते.',
    priceRange: '₹1-4 Lakh (before subsidy)',
    powerSource: 'Solar Panels (1-10 HP)',
    idealFor: 'All irrigation needs, remote areas',
    features: [
      '1-10 HP capacity range',
      'Submersible or surface type',
      'No electricity cost',
      '25+ year panel life',
      'Low maintenance',
      'Sell excess power to grid (net metering)',
    ],
    brands: ['Tata Solar', 'Shakti Solar', 'Loom Solar', 'Kirloskar', 'CRI'],
    marathiTips: [
      'PM कुसुम योजनेत 60-90% सबसिडी उपलब्ध',
      'पॅनेल दर महिन्याला स्वच्छ करा',
      'बोअरवेल + सोलर पंप = सर्वोत्तम पर्याय',
    ],
    subsidy: 'PM KUSUM: 60-90% central + state subsidy',
    icon: Icons.solar_power_rounded,
    color: Colors.orange,
  ),
  _EquipmentItem(
    name: 'Drone Sprayer',
    marathiName: 'ड्रोन फवारणी यंत्र',
    hindiName: 'ड्रोन स्प्रेयर',
    category: 'Spraying',
    description:
        'Modern agricultural drone for spraying pesticides and liquid fertilizers. Covers 5-8 acres/hour with precision application. Reduces chemical usage by 30% and eliminates farmer exposure.',
    marathiDescription:
        'कीटकनाशक आणि द्रव खत फवारणीसाठी आधुनिक कृषी ड्रोन. 5-8 एकर/तास अचूक फवारणी. रसायनांचा वापर 30% कमी आणि शेतकऱ्यांचा रासायनिक संपर्क टाळतो.',
    priceRange: '₹5-12 Lakh',
    powerSource: 'Rechargeable Battery (LiPo)',
    idealFor: 'Large farms, orchards, precision spraying',
    features: [
      'Tank capacity: 10-16 litres',
      'Coverage: 5-8 acres/hour',
      'GPS-guided auto flight',
      'Obstacle avoidance sensors',
      'Multiple nozzles for uniform spray',
      'Real-time monitoring via app',
    ],
    brands: ['Garuda Aerospace', 'IoTechWorld', 'DJI Agras', 'Marut Drones', 'TechEagle'],
    marathiTips: [
      'ड्रोन पायलट प्रशिक्षण DGCA कडून आवश्यक',
      'वाऱ्याच्या वेगात (15 km/h पेक्षा कमी) उडवा',
      'KCC (Custom Hiring) द्वारे भाड्याने उपलब्ध',
    ],
    subsidy: 'Sub-Mission on Agri Mechanization: up to 40%',
    icon: Icons.flight_rounded,
    color: Colors.purple,
  ),
  _EquipmentItem(
    name: 'Chaff Cutter',
    marathiName: 'कुट्टी मशीन (चाफ कटर)',
    hindiName: 'चैफ कटर / कुट्टी मशीन',
    category: 'Post-Harvest',
    description:
        'Machine for cutting fodder (hay, straw) into small pieces for livestock feed. Manual, motorized, and tractor-mounted types available. Essential for dairy farmers.',
    marathiDescription:
        'पशुखाद्यासाठी चारा (गवत, भुसा) बारीक कापणारे यंत्र. हातचलित, मोटर चलित आणि ट्रॅक्टर माउंटेड प्रकार उपलब्ध. दुग्ध व्यवसाय शेतकऱ्यांसाठी आवश्यक.',
    priceRange: '₹5K-50K',
    powerSource: 'Manual / Electric / Tractor',
    idealFor: 'Dairy farmers, livestock owners',
    features: [
      'Output: 500-2000 kg/hour',
      'Cuts 1-3 cm length pieces',
      '2-4 blade options',
      'Safety guards on all models',
      'Low power consumption',
      'Easy blade sharpening',
    ],
    brands: ['Rajkumar', 'Amar', 'KisanKraft', 'Mausam', 'Vidhata'],
    marathiTips: [
      'ब्लेड्स आठवड्यातून एकदा धार करा',
      'सेफ्टी गार्ड काढून वापरू नका',
      'ओल्या चाऱ्यासह सुका चारा मिसळा',
    ],
    subsidy: 'SMAM: 50% for SC/ST/Women farmers',
    icon: Icons.content_cut_rounded,
    color: Colors.lime,
  ),
  _EquipmentItem(
    name: 'Sprinkler System',
    marathiName: 'तुषार सिंचन (स्प्रिंकलर)',
    hindiName: 'स्प्रिंकलर सिंचन',
    category: 'Irrigation',
    description:
        'Overhead irrigation system that sprays water like rain. Covers large areas evenly. Suitable for cereals, pulses, and groundnut. Saves 30-40% water vs flood irrigation.',
    marathiDescription:
        'पावसासारखे पाणी शिंपडणारी ओव्हरहेड सिंचन प्रणाली. मोठ्या क्षेत्रावर एकसमान पाणी. गहू, कडधान्य, भुईमूग यासाठी योग्य. पूर सिंचनापेक्षा 30-40% पाणी बचत.',
    priceRange: '₹10K-50K/acre',
    powerSource: 'Pump operated (3-7.5 HP)',
    idealFor: 'Cereals, Pulses, Groundnut, Fodder',
    features: [
      'Coverage: 12-15 m radius per head',
      'Rain gun type for large areas',
      'Portable pipe system',
      'Uniform water distribution',
      'Frost protection capability',
      'Mini, micro, and giant sprinkler types',
    ],
    brands: ['Jain Irrigation', 'Netafim', 'Finolex', 'Captain', 'Premier'],
    marathiTips: [
      'PMKSY योजनेत 55% सबसिडी उपलब्ध',
      'सकाळी किंवा संध्याकाळी चालवा - बाष्पीभवन कमी',
      'नियमित फिल्टर साफसफाई करा',
    ],
    subsidy: 'PMKSY: 55% (General), 100% (SC/ST)',
    icon: Icons.waves_rounded,
    color: Colors.lightBlue,
  ),
  _EquipmentItem(
    name: 'Weighing Scale',
    marathiName: 'वजन काटा (इलेक्ट्रॉनिक)',
    hindiName: 'इलेक्ट्रॉनिक तराज़ू',
    category: 'Post-Harvest',
    description:
        'Electronic platform weighing scale for accurate measurement of farm produce before selling at mandi. Prevents cheating and ensures fair price. Available in 100 kg to 2 ton capacity.',
    marathiDescription:
        'मंडीत विक्रीपूर्वी शेतमालाचे अचूक वजन मोजण्यासाठी इलेक्ट्रॉनिक प्लॅटफॉर्म वजन काटा. फसवणूक टाळतो आणि योग्य भाव सुनिश्चित करतो.',
    priceRange: '₹2K-25K',
    powerSource: 'Battery / Electric',
    idealFor: 'Weighing produce for market',
    features: [
      'Capacity: 100 kg to 2 ton',
      'Accuracy: ±50 gm',
      'Digital LCD display',
      'Rechargeable battery backup',
      'Stainless steel platform',
      'Tare function for containers',
    ],
    brands: ['Ace', 'Phoenix', 'Essae', 'Keli', 'Swastik'],
    marathiTips: [
      'मंडीत स्वतःचा काटा न्या - फसवणूक टाळा',
      'दररोज शून्य कॅलिब्रेशन तपासा',
      'पावसात कव्हर करा - सर्किट खराब होतो',
    ],
    subsidy: 'FPO scheme: subsidized for farmer groups',
    icon: Icons.monitor_weight_rounded,
    color: Colors.blueGrey,
  ),
];

class _EquipmentDetailScreen extends StatelessWidget {
  final _EquipmentItem item;

  const _EquipmentDetailScreen({required this.item});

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
              title: Text(item.name),
              background: AppBarBackgroundImage(
                imageUrl: _equipmentImages[item.name] ?? '',
                fallbackIcon: item.icon,
                fallbackColor: item.color,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Names
                  Text('${item.marathiName} | ${item.hindiName}',
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),

                  // Description
                  Text(item.description,
                          style: const TextStyle(fontSize: 15, height: 1.6))
                      .animate()
                      .fadeIn(),

                  // Marathi Description
                  const SizedBox(height: 10),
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
                            Icon(Icons.translate_rounded,
                                size: 18, color: Colors.green.shade700),
                            const SizedBox(width: 6),
                            Text('मराठीत',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green.shade800)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(item.marathiDescription,
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.green.shade900)),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 20),

                  // Quick Info Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      _infoTile('Price', item.priceRange,
                          Icons.currency_rupee_rounded, Colors.orange),
                      _infoTile('Power', item.powerSource,
                          Icons.bolt_rounded, Colors.amber),
                      _infoTile('Category', item.category,
                          Icons.category_rounded, Colors.blue),
                      _infoTile('Subsidy', item.subsidy.split(':').first,
                          Icons.verified_rounded, Colors.green),
                    ],
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 16),

                  _detailRow('Ideal For', item.idealFor, Icons.check_circle_rounded),
                  _detailRow('Subsidy Info', item.subsidy, Icons.account_balance_rounded),

                  const SizedBox(height: 16),

                  // Features
                  Text('Features',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ...item.features.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_rounded,
                                size: 18, color: Colors.green.shade600),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(f,
                                    style: const TextStyle(
                                        fontSize: 14, height: 1.3))),
                          ],
                        ),
                      )),

                  const SizedBox(height: 16),

                  // Brands
                  Text('Popular Brands',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.brands
                        .map((b) => Chip(
                              label: Text(b, style: const TextStyle(fontSize: 13)),
                              backgroundColor:
                                  Colors.blueGrey.withValues(alpha: 0.1),
                            ))
                        .toList(),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 16),

                  // Marathi Tips
                  Text('मराठी टिप्स',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.green.shade800,
                          )),
                  const SizedBox(height: 8),
                  ...item.marathiTips.asMap().entries.map((entry) => Container(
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
                                      color: Colors.green.shade800)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(entry.value,
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.green.shade900)),
                            ),
                          ],
                        ),
                      )),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value, IconData icon, Color color) {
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
                        fontSize: 12,
                        color: color),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                Text(label,
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, IconData icon) {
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
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
