/// Irrigation Methods & Water Management screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/network_image_box.dart';

const _irrigationImages = {
  'Drip Irrigation': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/Drip_irrigation.jpg/320px-Drip_irrigation.jpg',
  'Sprinkler Irrigation': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e7/Sprinkler_irrigation_%28Slovakia%29.jpg/320px-Sprinkler_irrigation_%28Slovakia%29.jpg',
  'Flood / Surface Irrigation': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/06/Furrow_irrigated_corn.jpg/320px-Furrow_irrigated_corn.jpg',
  'Furrow Irrigation': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/81/Furrow_irrigation_in_Colorado.jpg/320px-Furrow_irrigation_in_Colorado.jpg',
  'Micro Sprinkler': 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c8/Micro_sprinkler.jpg/320px-Micro_sprinkler.jpg',
  'Rainwater Harvesting': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/54/Farm_pond.jpg/320px-Farm_pond.jpg',
};

class IrrigationScreen extends StatelessWidget {
  const IrrigationScreen({super.key});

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
              title: const Text('Irrigation / सिंचन'),
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = _irrigationMethods[index];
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
                          imageUrl: _irrigationImages[item.name] ?? '',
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
                                  _chip('Efficiency: ${item.efficiency}', Colors.cyan),
                                  _chip(item.costRange, Colors.orange),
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
              childCount: _irrigationMethods.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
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

  void _showDetail(BuildContext context, _IrrigationMethod item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _IrrigationDetailScreen(item: item),
      ),
    );
  }
}

class _IrrigationMethod {
  final String name, marathiName, description, marathiDescription;
  final String efficiency, costRange, waterSaving, suitableCrops;
  final List<String> advantages, disadvantages, marathiTips;
  final String subsidy;
  final IconData icon;
  final Color color;

  const _IrrigationMethod({
    required this.name,
    required this.marathiName,
    required this.description,
    required this.marathiDescription,
    required this.efficiency,
    required this.costRange,
    required this.waterSaving,
    required this.suitableCrops,
    required this.advantages,
    required this.disadvantages,
    required this.marathiTips,
    required this.subsidy,
    required this.icon,
    required this.color,
  });
}

final List<_IrrigationMethod> _irrigationMethods = [
  _IrrigationMethod(
    name: 'Drip Irrigation',
    marathiName: 'ठिबक सिंचन',
    description:
        'Water is delivered directly to plant roots through a network of pipes, emitters, and drippers. Most water-efficient method, saving 30-60% water. Ideal for row crops, orchards, and vegetables.',
    marathiDescription:
        'पाईप, एमिटर आणि ड्रिपरच्या जाळ्याद्वारे थेट मुळांना पाणी. सर्वात पाणी-कार्यक्षम पद्धत, 30-60% पाणी बचत. ऊस, कापूस, भाजीपाला, फळबागांसाठी उत्तम.',
    efficiency: '90-95%',
    costRange: '₹15K-80K/acre',
    waterSaving: '30-60% vs flood',
    suitableCrops: 'Sugarcane, Cotton, Vegetables, Orchards, Grapes',
    advantages: [
      'Highest water use efficiency (90-95%)',
      'Fertigation possible - saves fertilizer 25-30%',
      'Reduces weed growth significantly',
      'Uniform water distribution',
      'Works on uneven terrain',
      'Reduces labor cost',
      'Prevents waterlogging',
    ],
    disadvantages: [
      'High initial installation cost',
      'Clogging of emitters if water not filtered',
      'Requires regular maintenance',
      'Rodent damage to pipes',
      'Not suitable for closely spaced crops',
    ],
    marathiTips: [
      'PMKSY योजनेत 55% (सामान्य) ते 100% (SC/ST) सबसिडी',
      'फिल्टर स्वच्छ ठेवा - आठवड्यातून एकदा',
      'फर्टिगेशनद्वारे विद्राव्य खत द्या - 25% बचत',
      'उन्हाळ्यात दररोज 2-3 तास चालवा',
    ],
    subsidy: 'PMKSY: 55% General, 100% SC/ST',
    icon: Icons.water_drop_rounded,
    color: Colors.cyan,
  ),
  _IrrigationMethod(
    name: 'Sprinkler Irrigation',
    marathiName: 'तुषार सिंचन',
    description:
        'Water is sprayed in air through sprinkler heads, simulating rainfall. Suitable for cereals, pulses, and open field crops. Available in mini, micro, and rain gun types.',
    marathiDescription:
        'स्प्रिंकलर हेड्सद्वारे हवेत पाणी फवारले जाते, पावसासारखे. गहू, कडधान्य, भुईमूग यासाठी योग्य. मिनी, मायक्रो आणि रेन गन प्रकार उपलब्ध.',
    efficiency: '70-80%',
    costRange: '₹10K-50K/acre',
    waterSaving: '30-40% vs flood',
    suitableCrops: 'Wheat, Groundnut, Pulses, Fodder, Vegetables',
    advantages: [
      'Good for large area coverage',
      'Uniform distribution pattern',
      'Reduces soil erosion',
      'Frost protection capability',
      'Portable - can be moved between fields',
      'Rain gun covers 30-60 m radius',
    ],
    disadvantages: [
      'Wind affects spray pattern',
      'Higher evaporation loss than drip',
      'Not suitable for tall crops',
      'Water quality important (no salt)',
      'Higher energy consumption',
    ],
    marathiTips: [
      'सकाळी किंवा संध्याकाळी चालवा - बाष्पीभवन कमी',
      'PMKSY सबसिडी ठिबकसारखीच आहे',
      'गहू, मूग, भुईमूग यासाठी उत्तम',
      'पाईप जोडणी व्यवस्थित करा - गळती नको',
    ],
    subsidy: 'PMKSY: 55% General',
    icon: Icons.waves_rounded,
    color: Colors.blue,
  ),
  _IrrigationMethod(
    name: 'Flood / Surface Irrigation',
    marathiName: 'पूर सिंचन / पाट पद्धत',
    description:
        'Traditional method where water flows over the entire field through channels. Most common in India but least efficient. Water flows by gravity through furrows, basins, or border strips.',
    marathiDescription:
        'पारंपरिक पद्धत - पाण्याचे पाट करून संपूर्ण शेतात पाणी सोडणे. भारतात सर्वात जास्त वापरली जाते पण सर्वात कमी कार्यक्षम. गुरुत्वाकर्षणाने पाणी वाहते.',
    efficiency: '30-50%',
    costRange: '₹2K-10K/acre',
    waterSaving: '0% (baseline)',
    suitableCrops: 'Rice, Wheat, Sugarcane (traditional)',
    advantages: [
      'Lowest initial cost',
      'Simple - no technology needed',
      'Works with any water source',
      'Good for rice paddies (puddling)',
      'No maintenance of equipment',
    ],
    disadvantages: [
      'Highest water wastage (50-70%)',
      'Causes waterlogging and salinity',
      'Promotes weed growth',
      'Uneven water distribution',
      'Soil erosion on slopes',
      'High labor requirement',
    ],
    marathiTips: [
      'शक्यतो ठिबक किंवा तुषार सिंचनाकडे वळा',
      'सारे (बेड) पद्धत वापरल्यास 20% पाणी बचत',
      'भातशेतीसाठी SRI पद्धत वापरा - 40% पाणी बचत',
      'रात्री पाणी देणे टाळा - पाण्याचा अपव्यय होतो',
    ],
    subsidy: 'No specific subsidy (upgrade to drip/sprinkler)',
    icon: Icons.water_rounded,
    color: Colors.brown,
  ),
  _IrrigationMethod(
    name: 'Furrow Irrigation',
    marathiName: 'सारे / सरी पद्धत',
    description:
        'Water flows through small channels (furrows) between crop rows. Better than flooding for row crops like sugarcane, cotton, maize. Requires level land.',
    marathiDescription:
        'पिकांच्या ओळींमधून लहान पाटांद्वारे (सारे) पाणी वाहते. ऊस, कापूस, मका या पिकांसाठी पूर सिंचनापेक्षा चांगली. सपाट जमीन आवश्यक.',
    efficiency: '50-65%',
    costRange: '₹3K-8K/acre',
    waterSaving: '15-25% vs flood',
    suitableCrops: 'Sugarcane, Cotton, Maize, Vegetables',
    advantages: [
      'Better than flood irrigation',
      'Simple to implement',
      'Low cost',
      'Reduces waterlogging between rows',
      'Can combine with mulching',
    ],
    disadvantages: [
      'Requires laser leveling for best results',
      'Water loss at field ends',
      'Not suitable for close-spaced crops',
      'Labor intensive channel maintenance',
    ],
    marathiTips: [
      'लेझर लेव्हलिंग केल्यास पाणी बचत 20% वाढते',
      'सारे 60-90 सेमी अंतरावर करा',
      'मल्चिंगसह वापरल्यास उत्तम निकाल',
    ],
    subsidy: 'Laser leveling subsidy available under SMAM',
    icon: Icons.linear_scale_rounded,
    color: Colors.indigo,
  ),
  _IrrigationMethod(
    name: 'Micro Sprinkler',
    marathiName: 'सूक्ष्म तुषार सिंचन',
    description:
        'Small sprinklers placed near plants for localized irrigation. Combines benefits of drip and sprinkler. Ideal for orchards, plantations, and vegetables where canopy wetting is acceptable.',
    marathiDescription:
        'झाडांजवळ ठेवलेले लहान स्प्रिंकलर. ठिबक आणि तुषार दोन्हीचे फायदे एकत्र. फळबागा, वृक्षारोपण आणि भाजीपाल्यासाठी उत्तम.',
    efficiency: '80-85%',
    costRange: '₹12K-40K/acre',
    waterSaving: '40-50% vs flood',
    suitableCrops: 'Orchards (Mango, Pomegranate), Banana, Vegetables',
    advantages: [
      'Good for tree crops and orchards',
      'Covers root zone effectively',
      'Less clogging than drip emitters',
      'Cooling effect in summer',
      'Easy installation',
    ],
    disadvantages: [
      'Higher water use than drip',
      'Wind affects distribution',
      'Wetting of foliage (some diseases)',
    ],
    marathiTips: [
      'आंबा, डाळिंब, केळी बागांसाठी उत्तम',
      'PMKSY अंतर्गत सबसिडी उपलब्ध',
      'उन्हाळ्यात दोन वेळा चालवा',
    ],
    subsidy: 'PMKSY: Same as drip irrigation',
    icon: Icons.blur_on_rounded,
    color: Colors.teal,
  ),
  _IrrigationMethod(
    name: 'Rainwater Harvesting',
    marathiName: 'पावसाचे पाणी साठवण',
    description:
        'Collecting and storing rainwater for irrigation. Includes farm ponds, check dams, percolation tanks, and rooftop harvesting. Reduces dependence on groundwater.',
    marathiDescription:
        'सिंचनासाठी पावसाचे पाणी गोळा करणे आणि साठवणे. शेततळे, बंधारे, जिरायत टाक्या यांचा समावेश. भूजलावरील अवलंबित्व कमी करते.',
    efficiency: '60-70% (stored)',
    costRange: '₹50K-3 Lakh',
    waterSaving: 'Supplements 30-40%',
    suitableCrops: 'All crops (supplemental irrigation)',
    advantages: [
      'Free water source',
      'Recharges groundwater',
      'Reduces soil erosion',
      'Available even in drought years',
      'Improves water table',
      'Magel Tyala Shetatale scheme in Maharashtra',
    ],
    disadvantages: [
      'Initial construction cost',
      'Evaporation loss from open ponds',
      'Land requirement for pond',
      'Depends on rainfall quantity',
    ],
    marathiTips: [
      'मागेल त्याला शेततळे योजना - 75,000-1 लाख अनुदान',
      'शेततळ्याला प्लास्टिक अस्तर लावा - पाणी गळती थांबते',
      'जलयुक्त शिवार अभियानाचा लाभ घ्या',
      'शेततळ्यात मत्स्यपालनही करता येते',
    ],
    subsidy: 'Magel Tyala Shetatale: ₹75K-1 Lakh',
    icon: Icons.cloud_rounded,
    color: Colors.deepPurple,
  ),
];

class _IrrigationDetailScreen extends StatelessWidget {
  final _IrrigationMethod item;

  const _IrrigationDetailScreen({required this.item});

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
                imageUrl: _irrigationImages[item.name] ?? '',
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
                  Text(item.description,
                      style: const TextStyle(fontSize: 15, height: 1.6))
                      .animate().fadeIn(),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.cyan.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.cyan.shade200),
                    ),
                    child: Text(item.marathiDescription,
                        style: TextStyle(fontSize: 14, height: 1.5, color: Colors.cyan.shade900)),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 20),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                    children: [
                      _tile('Efficiency', item.efficiency, Icons.speed_rounded, Colors.green),
                      _tile('Cost', item.costRange, Icons.currency_rupee_rounded, Colors.orange),
                      _tile('Water Saving', item.waterSaving, Icons.water_drop_rounded, Colors.cyan),
                      _tile('Subsidy', item.subsidy.split(':').first, Icons.verified_rounded, Colors.purple),
                    ],
                  ),

                  const SizedBox(height: 16),
                  _row('Suitable Crops', item.suitableCrops, Icons.eco_rounded),
                  _row('Subsidy Info', item.subsidy, Icons.account_balance_rounded),

                  const SizedBox(height: 16),
                  _section(context, 'Advantages ✅', item.advantages, Colors.green),
                  const SizedBox(height: 12),
                  _section(context, 'Disadvantages ❌', item.disadvantages, Colors.red),

                  const SizedBox(height: 16),
                  Text('मराठी टिप्स',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.cyan.shade800)),
                  const SizedBox(height: 8),
                  ...item.marathiTips.map((t) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.cyan.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.cyan.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.tips_and_updates_rounded,
                                size: 18, color: Colors.cyan.shade700),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t,
                                style: TextStyle(fontSize: 13, color: Colors.cyan.shade900))),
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

  Widget _tile(String label, String value, IconData icon, Color color) {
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
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: color)),
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, IconData icon) {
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

  Widget _section(BuildContext context, String title, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...items.map((i) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 8, color: color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(i, style: const TextStyle(fontSize: 14, height: 1.4))),
                ],
              ),
            )),
      ],
    );
  }
}
