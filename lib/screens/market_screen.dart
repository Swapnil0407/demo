/// Market Prices screen - MSP, APMC mandi rates for major crops
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/static_content_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_card.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<StaticContentProvider>(context, listen: false);
      provider.fetchSection('msp_kharif');
      provider.fetchSection('msp_rabi');
      provider.fetchSection('mandi');
      provider.fetchSection('market_tips');
    });
  }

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
                title: const Text('Market / बाजारभाव', style: TextStyle(fontSize: 16)),
                background: Container(
                  decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                ),
              ),
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                indicatorColor: Colors.white,
                tabs: [
                  Tab(icon: Icon(Icons.gavel, size: 18), text: 'MSP'),
                  Tab(icon: Icon(Icons.store, size: 18), text: 'Mandi'),
                  Tab(icon: Icon(Icons.tips_and_updates, size: 18), text: 'Tips'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildMSPTab(context),
              _buildMandiTab(context),
              _buildTipsTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMSPTab(BuildContext context) {
    final provider = Provider.of<StaticContentProvider>(context);
    final kharifCards = provider.getCards('msp_kharif');
    final rabiCards = provider.getCards('msp_rabi');
    final kharif = kharifCards.isNotEmpty
        ? kharifCards.map((c) => c.data.map((k, v) => MapEntry(k, v.toString()))).toList()
        : _mspKharif;
    final rabi = rabiCards.isNotEmpty
        ? rabiCards.map((c) => c.data.map((k, v) => MapEntry(k, v.toString()))).toList()
        : _mspRabi;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            '🇮🇳 Minimum Support Price (MSP) 2024-25\nGovernment of India - Fixed by CACP\nकिमान आधारभूत किंमत (MSP) 2024-25',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ).animate().fadeIn(),
        const SizedBox(height: 12),
        ...kharif.asMap().entries.map((e) => AnimatedCard(
              index: e.key,
              child: _mspTile(context, e.value, Colors.green),
            )),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(),
        ),
        Text('  Rabi Crops / रब्बी पिके',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Colors.brown.shade700)),
        const SizedBox(height: 8),
        ...rabi.asMap().entries.map((e) => AnimatedCard(
              index: e.key + kharif.length,
              child: _mspTile(context, e.value, Colors.brown),
            )),
      ],
    );
  }

  Widget _mspTile(BuildContext context, Map<String, String> crop, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.grass_rounded, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${crop['name']} (${crop['marathi']})',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text('Variety: ${crop['variety']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${crop['msp']}/qtl',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 14)),
              Text(crop['change'] ?? '',
                  style: TextStyle(
                      color: Colors.green.shade600, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMandiTab(BuildContext context) {
    final provider = Provider.of<StaticContentProvider>(context);
    final mandiCards = provider.getCards('mandi');
    final mandis = mandiCards.isNotEmpty
        ? mandiCards.map((c) => c.data.map((k, v) => MapEntry(k, v.toString()))).toList()
        : _mandiList;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            '🏪 Major APMC Mandis in Maharashtra\nप्रमुख कृषी उत्पन्न बाजार समित्या (APMC)\nPrices vary daily based on demand & arrival',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ).animate().fadeIn(),
        const SizedBox(height: 12),
        ...mandis.asMap().entries.map((e) => AnimatedCard(
              index: e.key,
              child: _mandiTile(context, e.value),
            )),
      ],
    );
  }

  Widget _mandiTile(BuildContext context, Map<String, String> mandi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(mandi['name']!,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                        fontSize: 13)),
              ),
              const SizedBox(width: 8),
              Text('(${mandi['marathi']})',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text('📍 ${mandi['location']}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          const SizedBox(height: 4),
          Text('🌾 Major crops: ${mandi['crops']}',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text('📱 ${mandi['contact']}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
          if (mandi['special'] != null) ...[
            const SizedBox(height: 4),
            Text('⭐ ${mandi['special']}',
                style: TextStyle(
                    color: Colors.orange.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }

  Widget _buildTipsTab(BuildContext context) {
    final provider = Provider.of<StaticContentProvider>(context);
    final tipsCards = provider.getCards('market_tips');
    final tips = tipsCards.isNotEmpty
        ? tipsCards.map((c) => c.data.map((k, v) => MapEntry(k, v.toString()))).toList()
        : _marketTips;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...tips.asMap().entries.map((e) => AnimatedCard(
              index: e.key,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.value['title']!,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(e.value['desc']!,
                        style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                            height: 1.5)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(e.value['marathi']!,
                          style: TextStyle(
                              color: Colors.orange.shade800,
                              fontSize: 12,
                              height: 1.4)),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

// MSP Kharif 2024-25 (Government of India approved)
final List<Map<String, String>> _mspKharif = [
  {'name': 'Paddy (Common)', 'marathi': 'भात (सामान्य)', 'variety': 'Common', 'msp': '2300', 'change': '↑ ₹117 from last year'},
  {'name': 'Paddy (Grade A)', 'marathi': 'भात (ग्रेड A)', 'variety': 'Grade A', 'msp': '2320', 'change': '↑ ₹117'},
  {'name': 'Jowar (Hybrid)', 'marathi': 'ज्वारी (हायब्रीड)', 'variety': 'Hybrid', 'msp': '3371', 'change': '↑ ₹150'},
  {'name': 'Jowar (Maldandi)', 'marathi': 'ज्वारी (मालदांडी)', 'variety': 'Maldandi', 'msp': '3421', 'change': '↑ ₹150'},
  {'name': 'Bajra', 'marathi': 'बाजरी', 'variety': 'All', 'msp': '2625', 'change': '↑ ₹175'},
  {'name': 'Maize', 'marathi': 'मका', 'variety': 'All', 'msp': '2225', 'change': '↑ ₹135'},
  {'name': 'Tur/Arhar', 'marathi': 'तूर', 'variety': 'All', 'msp': '7550', 'change': '↑ ₹550'},
  {'name': 'Moong', 'marathi': 'मूग', 'variety': 'All', 'msp': '8682', 'change': '↑ ₹524'},
  {'name': 'Urad', 'marathi': 'उडीद', 'variety': 'All', 'msp': '7400', 'change': '↑ ₹400'},
  {'name': 'Groundnut', 'marathi': 'भुईमूग', 'variety': 'In shell', 'msp': '6783', 'change': '↑ ₹406'},
  {'name': 'Soybean (Yellow)', 'marathi': 'सोयाबीन', 'variety': 'Yellow', 'msp': '4892', 'change': '↑ ₹292'},
  {'name': 'Cotton (Medium)', 'marathi': 'कापूस (मध्यम)', 'variety': 'Medium staple', 'msp': '7121', 'change': '↑ ₹501'},
  {'name': 'Cotton (Long)', 'marathi': 'कापूस (लांब)', 'variety': 'Long staple', 'msp': '7521', 'change': '↑ ₹521'},
  {'name': 'Sunflower', 'marathi': 'सूर्यफूल', 'variety': 'All', 'msp': '7280', 'change': '↑ ₹312'},
  {'name': 'Sesame/Til', 'marathi': 'तीळ', 'variety': 'All', 'msp': '9267', 'change': '↑ ₹632'},
];

final List<Map<String, String>> _mspRabi = [
  {'name': 'Wheat', 'marathi': 'गहू', 'variety': 'All', 'msp': '2275', 'change': '↑ ₹150'},
  {'name': 'Barley', 'marathi': 'जव', 'variety': 'All', 'msp': '1850', 'change': '↑ ₹115'},
  {'name': 'Gram/Chana', 'marathi': 'हरभरा', 'variety': 'Desi', 'msp': '5650', 'change': '↑ ₹200'},
  {'name': 'Masur/Lentil', 'marathi': 'मसूर', 'variety': 'All', 'msp': '6425', 'change': '↑ ₹425'},
  {'name': 'Mustard/Rapeseed', 'marathi': 'मोहरी', 'variety': 'All', 'msp': '5650', 'change': '↑ ₹200'},
  {'name': 'Safflower', 'marathi': 'करडई', 'variety': 'All', 'msp': '5800', 'change': '↑ ₹150'},
];

final List<Map<String, String>> _mandiList = [
  {
    'name': 'Vashi APMC',
    'marathi': 'वाशी',
    'location': 'Navi Mumbai, Maharashtra',
    'crops': 'Onion, Potato, Tomato, Vegetables, Fruits',
    'contact': 'Market helpline: 1800-233-4455',
    'special': 'Asia\'s largest wholesale market for fruits & vegetables',
  },
  {
    'name': 'Lasalgaon APMC',
    'marathi': 'लासलगाव',
    'location': 'Nashik Dist., Maharashtra',
    'crops': 'Onion (largest in Asia), Grapes, Tomato',
    'contact': 'Market office: 02550-250287',
    'special': 'Asia\'s largest onion market - price benchmark for India',
  },
  {
    'name': 'Pune Market Yard',
    'marathi': 'पुणे मार्केट यार्ड',
    'location': 'Gultekdi, Pune',
    'crops': 'All vegetables, fruits, grains, spices',
    'contact': 'Market helpline: 020-24261770',
  },
  {
    'name': 'Solapur APMC',
    'marathi': 'सोलापूर',
    'location': 'Solapur, Maharashtra',
    'crops': 'Tur, Gram, Jowar, Onion, Pomegranate',
    'contact': 'Market office: 0217-2725063',
    'special': 'Major tur (pigeon pea) trading center',
  },
  {
    'name': 'Nagpur APMC',
    'marathi': 'नागपूर',
    'location': 'Kalamna, Nagpur',
    'crops': 'Oranges, Cotton, Soybean, Paddy, Pulses',
    'contact': 'Market office: 0712-2710254',
    'special': 'Orange City - largest citrus market',
  },
  {
    'name': 'Sangli APMC',
    'marathi': 'सांगली',
    'location': 'Sangli, Maharashtra',
    'crops': 'Turmeric, Grapes, Sugarcane, Raisins',
    'contact': 'Market office: 0233-2374437',
    'special': 'Major turmeric (haldi) trading center',
  },
  {
    'name': 'Kolhapur APMC',
    'marathi': 'कोल्हापूर',
    'location': 'Kolhapur, Maharashtra',
    'crops': 'Jaggery (Gul), Sugarcane, Vegetables',
    'contact': 'Market office: 0231-2654438',
    'special': 'Famous for Kolhapuri Gul (jaggery)',
  },
  {
    'name': 'Latur APMC',
    'marathi': 'लातूर',
    'location': 'Latur, Maharashtra',
    'crops': 'Soybean, Tur, Gram, Jowar',
    'contact': 'Market office: 02382-243333',
    'special': 'Largest soybean market in Maharashtra',
  },
];

final List<Map<String, String>> _marketTips = [
  {
    'title': '📊 Check eNAM before selling',
    'desc': 'Register on eNAM (National Agriculture Market) portal for transparent bidding. Compare prices across 1000+ mandis. Direct payment to bank account via APMC.',
    'marathi': 'eNAM (राष्ट्रीय कृषी बाजार) वर नोंदणी करा. 1000+ बाजारांमध्ये भाव तुलना करा. थेट बँक खात्यात पेमेंट मिळते.',
  },
  {
    'title': '📱 Use Agmarknet for daily prices',
    'desc': 'Visit agmarknet.gov.in or download the app for real-time mandi prices. Check min, max and modal prices for your crop in nearby mandis before deciding where to sell.',
    'marathi': 'agmarknet.gov.in वर दररोजचे बाजारभाव पहा. जवळच्या बाजारांतील कमीत कमी, जास्तीत जास्त आणि सरासरी भाव तपासा.',
  },
  {
    'title': '🏦 MSP procurement centers',
    'desc': 'Government purchases crops at MSP through FCI, NAFED, and state agencies. Register at your nearest procurement center during the designated period. Bring Aadhaar, land records, and bank passbook.',
    'marathi': 'सरकार MSP वर FCI, NAFED आणि राज्य संस्थांमार्फत खरेदी करते. जवळच्या खरेदी केंद्रावर नोंदणी करा. आधार, 7/12, बँक पासबुक आणा.',
  },
  {
    'title': '📦 Grading & sorting increases price',
    'desc': 'Properly graded and sorted produce fetches 15-25% higher prices. Use AGMARK grading standards. Clean, dry and well-packed produce sells better.',
    'marathi': 'योग्य प्रतवारी आणि वर्गीकरण केल्यास 15-25% जास्त भाव मिळतो. AGMARK प्रमाणे प्रतवारी करा. स्वच्छ, कोरडे आणि चांगल्या पॅकिंगमध्ये मालाची विक्री करा.',
  },
  {
    'title': '📋 FPO - Farmer Producer Organization',
    'desc': 'Join or form an FPO (Farmer Producer Organization) for better bargaining power. FPOs can negotiate bulk prices, access institutional buyers, and reduce middlemen costs.',
    'marathi': 'शेतकरी उत्पादक कंपनी (FPO) मध्ये सहभागी व्हा. FPO मुळे बाजारभाव वाढतो, मध्यस्थ कमी होतात, आणि संस्थात्मक खरेदीदार मिळतात.',
  },
  {
    'title': '⏰ Best time to sell different crops',
    'desc': 'Onion: Sell in Nov-Dec or May-June when prices peak. Soybean: Hold for 2-3 months after harvest for better rates. Cotton: Sell when CCI procurement starts.',
    'marathi': 'कांदा: नोव्हें-डिसें किंवा मे-जून मध्ये विक्री करा. सोयाबीन: काढणीनंतर 2-3 महिने साठवा. कापूस: CCI खरेदी सुरू झाल्यावर विक्री करा.',
  },
  {
    'title': '🏠 Warehouse & cold storage',
    'desc': 'Use WDRA (Warehouse Development Regulatory Authority) registered warehouses. Get Negotiable Warehouse Receipt (NWR) for pledged loans. Cold storage for onion, potato, fruits.',
    'marathi': 'WDRA नोंदणीकृत गोदामांचा वापर करा. NWR (निगोशिएबल वेअरहाउस रिसीट) वर कर्ज मिळते. कांदा, बटाटा, फळांसाठी शीतगृह वापरा.',
  },
  {
    'title': '💰 PM-AASHA Scheme',
    'desc': 'If market price falls below MSP, PM-AASHA scheme provides: Price Support Scheme (PSS), Price Deficiency Payment (PDP), or Private Procurement & Stockist Scheme (PPSS).',
    'marathi': 'बाजारभाव MSP पेक्षा कमी झाल्यास PM-AASHA योजनेतून: किंमत आधार योजना (PSS), किंमत तफावत भरपाई (PDP), किंवा खाजगी खरेदी योजना (PPSS) मिळते.',
  },
];
