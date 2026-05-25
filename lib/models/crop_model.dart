/// Crop data model with Indian agricultural data
library;

class CropModel {
  final String id;
  final String name;
  final String hindiName;
  final String marathiName;
  final String season; // Kharif, Rabi, Zaid
  final String description;
  final String marathiDescription;
  final String imageUrl;
  final double waterRequirement; // mm per season
  final String expectedYield;
  final double marketPrice; // INR per quintal
  final String soilType;
  final String sowingTime;
  final String harvestTime;
  final String growingPeriod;
  final List<String> majorStates;
  final List<String> fertilizers;
  final List<String> marathiTips;

  CropModel({
    required this.id,
    required this.name,
    required this.hindiName,
    this.marathiName = '',
    required this.season,
    required this.description,
    this.marathiDescription = '',
    required this.imageUrl,
    required this.waterRequirement,
    required this.expectedYield,
    required this.marketPrice,
    required this.soilType,
    required this.sowingTime,
    required this.harvestTime,
    required this.growingPeriod,
    required this.majorStates,
    required this.fertilizers,
    this.marathiTips = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'hindiName': hindiName,
        'marathiName': marathiName,
        'season': season,
        'description': description,
        'marathiDescription': marathiDescription,
        'imageUrl': imageUrl,
        'waterRequirement': waterRequirement,
        'expectedYield': expectedYield,
        'marketPrice': marketPrice,
        'soilType': soilType,
        'sowingTime': sowingTime,
        'harvestTime': harvestTime,
        'growingPeriod': growingPeriod,
        'majorStates': majorStates,
        'fertilizers': fertilizers,
      };

  factory CropModel.fromMap(Map<String, dynamic> map) {
    return CropModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      hindiName: map['hindiName'] ?? '',
      marathiName: map['marathiName'] ?? '',
      season: map['season'] ?? '',
      description: map['description'] ?? '',
      marathiDescription: map['marathiDescription'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      waterRequirement: (map['waterRequirement'] as num?)?.toDouble() ?? 0,
      expectedYield: map['expectedYield'] ?? '',
      marketPrice: (map['marketPrice'] as num?)?.toDouble() ?? 0,
      soilType: map['soilType'] ?? '',
      sowingTime: map['sowingTime'] ?? '',
      harvestTime: map['harvestTime'] ?? '',
      growingPeriod: map['growingPeriod'] ?? '',
      majorStates: List<String>.from(map['majorStates'] ?? []),
      fertilizers: List<String>.from(map['fertilizers'] ?? []),
    );
  }

  /// Get all sample Indian crops data
  static List<CropModel> getSampleCrops() {
    return [
      CropModel(
        id: '1',
        name: 'Rice',
        hindiName: 'चावल (Chawal)',
        marathiName: 'तांदूळ (Tandool)',
        season: 'Kharif',
        description:
            'Rice is the most important food crop of India, grown in almost all states. India is the second largest producer of rice in the world.',
        marathiDescription:
            'तांदूळ हे भारतातील सर्वात महत्त्वाचे अन्नधान्य पीक आहे. भारत जगातील दुसरा सर्वात मोठा तांदूळ उत्पादक देश आहे. महाराष्ट्रातील कोकण भागात भातशेती मोठ्या प्रमाणावर केली जाते.',
        imageUrl: '',
        waterRequirement: 1200,
        expectedYield: '25-30 quintals/hectare',
        marketPrice: 2040,
        soilType: 'Clayey loam, alluvial soil',
        sowingTime: 'June - July',
        harvestTime: 'November - December',
        growingPeriod: '120-150 days',
        majorStates: ['West Bengal', 'UP', 'Punjab', 'Tamil Nadu', 'AP', 'Maharashtra'],
        fertilizers: ['Urea', 'DAP', 'MOP', 'Zinc Sulphate'],
        marathiTips: ['भात लावणीपूर्वी शेत चांगले नांगरून घ्या', 'पाण्याचा निचरा योग्य असावा', 'रोपे २५-३० दिवसांची असावीत'],
      ),
      CropModel(
        id: '2',
        name: 'Wheat',
        hindiName: 'गेहूं (Gehun)',
        marathiName: 'गहू (Gahu)',
        season: 'Rabi',
        description:
            'Wheat is the second most important cereal crop in India. It requires cool growing season and bright sunshine at harvest.',
        marathiDescription:
            'गहू हे भारतातील दुसरे सर्वात महत्त्वाचे धान्य पीक आहे. थंड हवामान आणि कापणीच्या वेळी चांगले ऊन लागते. महाराष्ट्रात नगर, सोलापूर, पुणे भागात गहू पिकवला जातो.',
        imageUrl: '',
        waterRequirement: 450,
        expectedYield: '30-40 quintals/hectare',
        marketPrice: 2275,
        soilType: 'Well-drained loamy soil',
        sowingTime: 'October - November',
        harvestTime: 'March - April',
        growingPeriod: '120-150 days',
        majorStates: ['UP', 'Punjab', 'Haryana', 'MP', 'Rajasthan'],
        fertilizers: ['Urea', 'DAP', 'SSP', 'MOP'],
        marathiTips: ['पेरणीपूर्वी बियाणे बीजप्रक्रिया करा', 'पहिले पाणी मुकुटमूळ अवस्थेत द्या', 'गव्हाला ४-५ पाणी लागतात'],
      ),
      CropModel(
        id: '3',
        name: 'Cotton',
        hindiName: 'कपास (Kapas)',
        marathiName: 'कापूस (Kapus)',
        season: 'Kharif',
        description:
            'Cotton is the most important fiber crop in India. It is also called "White Gold" due to its commercial importance.',
        marathiDescription:
            'कापूस हे भारतातील सर्वात महत्त्वाचे तंतुमय पीक आहे. याला "पांढरे सोने" असेही म्हणतात. महाराष्ट्रात विदर्भ, मराठवाडा, खानदेश भागात कापूस मोठ्या प्रमाणावर पिकवला जातो.',
        imageUrl: '',
        waterRequirement: 700,
        expectedYield: '15-20 quintals/hectare',
        marketPrice: 6620,
        soilType: 'Black cotton soil (Regur)',
        sowingTime: 'April - May',
        harvestTime: 'October - January',
        growingPeriod: '150-180 days',
        majorStates: ['Gujarat', 'Maharashtra', 'Telangana', 'Karnataka', 'MP'],
        fertilizers: ['Urea', 'DAP', 'MOP', 'Sulphur'],
        marathiTips: ['बोंड अळी नियंत्रणासाठी फेरोमोन सापळे वापरा', 'रासायनिक खतांचा संतुलित वापर करा', 'शेंदरी बोंड अळीसाठी BT कापूस वापरा'],
      ),
      CropModel(
        id: '4',
        name: 'Sugarcane',
        hindiName: 'गन्ना (Ganna)',
        marathiName: 'ऊस (Oos)',
        season: 'Kharif',
        description:
            'Sugarcane is a tropical and subtropical crop grown for sugar production. India is the second largest producer of sugarcane.',
        marathiDescription:
            'ऊस हे उष्णकटिबंधीय पीक असून साखर उत्पादनासाठी पिकवले जाते. महाराष्ट्र हा भारतातील प्रमुख ऊस उत्पादक राज्य आहे. कोल्हापूर, सांगली, सोलापूर, पुणे या जिल्ह्यांमध्ये ऊसाची शेती मोठ्या प्रमाणावर होते.',
        imageUrl: '',
        waterRequirement: 2000,
        expectedYield: '700-800 quintals/hectare',
        marketPrice: 315,
        soilType: 'Deep loamy soil',
        sowingTime: 'February - March',
        harvestTime: 'December - March',
        growingPeriod: '10-12 months',
        majorStates: ['UP', 'Maharashtra', 'Karnataka', 'Tamil Nadu', 'Bihar'],
        fertilizers: ['Urea', 'SSP', 'MOP', 'FYM'],
        marathiTips: ['ऊसाला ठिबक सिंचन वापरा', 'आंतरपिकात भुईमूग किंवा मूग घ्या', 'ऊस तोडणीनंतर खोडवा ठेवल्यास खर्च कमी होतो'],
      ),
      CropModel(
        id: '5',
        name: 'Soybean',
        hindiName: 'सोयाबीन',
        marathiName: 'सोयाबीन',
        season: 'Kharif',
        description:
            'Soybean is an important oilseed crop rich in protein. India is one of the leading producers of soybean in the world.',
        marathiDescription:
            'सोयाबीन हे प्रथिनयुक्त महत्त्वाचे तेलबिया पीक आहे. महाराष्ट्रातील विदर्भ, मराठवाडा आणि पश्चिम महाराष्ट्रात हे प्रमुख खरीप पीक आहे. लातूर, नांदेड, अमरावती जिल्ह्यांमध्ये सोयाबीन मोठ्या प्रमाणावर पिकवले जाते.',
        imageUrl: '',
        waterRequirement: 450,
        expectedYield: '20-25 quintals/hectare',
        marketPrice: 4600,
        soilType: 'Well-drained black or loamy soil',
        sowingTime: 'June - July',
        harvestTime: 'September - October',
        growingPeriod: '90-110 days',
        majorStates: ['MP', 'Maharashtra', 'Rajasthan', 'Karnataka'],
        fertilizers: ['Rhizobium culture', 'DAP', 'SSP', 'MOP'],
        marathiTips: ['पेरणीपूर्वी रायझोबियम बीजप्रक्रिया करा', 'फुलोरा अवस्थेत पाणी द्या', 'खोड माशी नियंत्रणासाठी थायमेथोक्सम वापरा'],
      ),
      CropModel(
        id: '6',
        name: 'Maize',
        hindiName: 'मक्का (Makka)',
        marathiName: 'मका (Maka)',
        season: 'Kharif',
        description:
            'Maize is the third most important cereal crop in India, used for food, feed, and industrial purposes.',
        marathiDescription:
            'मका हे भारतातील तिसरे सर्वात महत्त्वाचे धान्य पीक आहे. अन्न, पशुखाद्य आणि औद्योगिक कारणांसाठी वापरले जाते. महाराष्ट्रात औरंगाबाद, नाशिक भागात मका पिकवला जातो.',
        imageUrl: '',
        waterRequirement: 500,
        expectedYield: '40-50 quintals/hectare',
        marketPrice: 2090,
        soilType: 'Well-drained sandy loam to loam',
        sowingTime: 'June - July',
        harvestTime: 'September - October',
        growingPeriod: '80-110 days',
        majorStates: ['Karnataka', 'MP', 'Bihar', 'Tamil Nadu', 'Rajasthan'],
        fertilizers: ['Urea', 'DAP', 'MOP', 'Zinc Sulphate'],
        marathiTips: ['मक्याला जमिनीत ओलावा टिकवा', 'लष्करी अळी नियंत्रणासाठी इमामेक्टिन बेंझोएट फवारा', 'वेळेवर खुरपणी करा'],
      ),
      CropModel(
        id: '7',
        name: 'Groundnut',
        hindiName: 'मूंगफली (Moongphali)',
        marathiName: 'भुईमूग (Bhuimug)',
        season: 'Kharif',
        description:
            'Groundnut is the most important oilseed crop in India, also known as peanut. It is rich in oil and protein.',
        marathiDescription:
            'भुईमूग हे भारतातील सर्वात महत्त्वाचे तेलबिया पीक आहे. तेल आणि प्रथिने यांचा समृद्ध स्रोत आहे. कोल्हापूर, सातारा, सोलापूर भागात भुईमूग पिकवला जातो.',
        imageUrl: '',
        waterRequirement: 500,
        expectedYield: '15-20 quintals/hectare',
        marketPrice: 5850,
        soilType: 'Sandy loam, well-drained light soil',
        sowingTime: 'June - July',
        harvestTime: 'October - November',
        growingPeriod: '100-130 days',
        majorStates: ['Gujarat', 'Rajasthan', 'Tamil Nadu', 'AP', 'Karnataka'],
        fertilizers: ['Gypsum', 'DAP', 'SSP', 'FYM'],
        marathiTips: ['भुईमुगाला जिप्सम खत आवश्यक', 'फुलोरा अवस्थेत पाणी देणे गरजेचे', 'काढणीनंतर ४-५ दिवस वाळवा'],
      ),
      CropModel(
        id: '8',
        name: 'Mustard',
        hindiName: 'सरसों (Sarson)',
        marathiName: 'मोहरी (Mohari)',
        season: 'Rabi',
        description:
            'Mustard is the second important oilseed crop in India. It is widely used for cooking oil in North India.',
        marathiDescription:
            'मोहरी हे भारतातील दुसरे महत्त्वाचे तेलबिया पीक आहे. उत्तर भारतात स्वयंपाकासाठी मोहरीचे तेल मोठ्या प्रमाणावर वापरले जाते.',
        imageUrl: '',
        waterRequirement: 300,
        expectedYield: '12-15 quintals/hectare',
        marketPrice: 5650,
        soilType: 'Sandy loam to clay loam',
        sowingTime: 'October - November',
        harvestTime: 'February - March',
        growingPeriod: '110-140 days',
        majorStates: ['Rajasthan', 'Haryana', 'MP', 'UP', 'Gujarat'],
        fertilizers: ['Urea', 'DAP', 'Sulphur', 'Zinc'],
        marathiTips: ['मोहरीला थंड हवामान लागते', 'मावा किडीसाठी इमिडाक्लोप्रिड फवारा'],
      ),
      CropModel(
        id: '9',
        name: 'Potato',
        hindiName: 'आलू (Aalu)',
        marathiName: 'बटाटा (Batata)',
        season: 'Rabi',
        description:
            'Potato is the most important vegetable crop in India. It is used as both food and raw material for industries.',
        marathiDescription:
            'बटाटा हे भारतातील सर्वात महत्त्वाचे भाजीपाला पीक आहे. अन्न आणि उद्योगासाठी कच्चा माल म्हणून वापरले जाते. पुणे, सातारा, नाशिक भागात बटाटा शेती होते.',
        imageUrl: '',
        waterRequirement: 500,
        expectedYield: '200-250 quintals/hectare',
        marketPrice: 800,
        soilType: 'Sandy loam with good drainage',
        sowingTime: 'October - November',
        harvestTime: 'January - March',
        growingPeriod: '80-120 days',
        majorStates: ['UP', 'West Bengal', 'Bihar', 'Gujarat', 'Punjab'],
        fertilizers: ['Urea', 'DAP', 'MOP', 'FYM'],
        marathiTips: ['करपा रोगासाठी मॅन्कोझेब फवारणी करा', 'बियाणे कापताना निर्जंतुक सुरीने कापा', 'चांगल्या उत्पादनासाठी रिजर वापरा'],
      ),
      CropModel(
        id: '10',
        name: 'Chickpea',
        hindiName: 'चना (Chana)',
        marathiName: 'हरभरा (Harbhara)',
        season: 'Rabi',
        description:
            'Chickpea (Gram) is the most important pulse crop in India, rich in protein and widely consumed.',
        marathiDescription:
            'हरभरा हे भारतातील सर्वात महत्त्वाचे कडधान्य पीक आहे. प्रथिनांचा उत्तम स्रोत. महाराष्ट्रात जालना, बीड, लातूर भागात हरभरा पिकवला जातो.',
        imageUrl: '',
        waterRequirement: 350,
        expectedYield: '15-18 quintals/hectare',
        marketPrice: 5440,
        soilType: 'Sandy loam to clay loam',
        sowingTime: 'October - November',
        harvestTime: 'February - March',
        growingPeriod: '90-120 days',
        majorStates: ['MP', 'Rajasthan', 'Maharashtra', 'UP', 'Karnataka'],
        fertilizers: ['Rhizobium', 'DAP', 'Sulphur', 'Zinc'],
        marathiTips: ['हरभऱ्याला जास्त पाणी देऊ नका', 'घाटे अळी नियंत्रणासाठी HaNPV वापरा', 'मर रोग टाळण्यासाठी बीजप्रक्रिया करा'],
      ),
      CropModel(
        id: '11',
        name: 'Onion',
        hindiName: 'प्याज (Pyaaz)',
        marathiName: 'कांदा (Kanda)',
        season: 'Rabi',
        description:
            'Onion is one of the most important commercial vegetable crops in India. Maharashtra is the largest producer.',
        marathiDescription:
            'कांदा हे महाराष्ट्राचे सर्वात महत्त्वाचे नगदी पीक आहे. नाशिक जिल्हा "कांद्याची पंढरी" म्हणून ओळखला जातो. लासलगाव ही आशियातील सर्वात मोठी कांदा बाजारपेठ आहे.',
        imageUrl: '',
        waterRequirement: 400,
        expectedYield: '200-300 quintals/hectare',
        marketPrice: 1200,
        soilType: 'Sandy loam, well-drained',
        sowingTime: 'November - December (Rabi), June (Kharif)',
        harvestTime: 'April - May (Rabi)',
        growingPeriod: '120-150 days',
        majorStates: ['Maharashtra', 'Karnataka', 'MP', 'Gujarat', 'Rajasthan'],
        fertilizers: ['DAP', 'MOP', 'Sulphur', 'FYM'],
        marathiTips: ['कांद्याची रोपे ६-८ आठवड्यांची असावीत', 'काढणीनंतर ३-४ दिवस शेतातच सुकवा', 'थ्रिप्स नियंत्रणासाठी फिप्रोनिल फवारा'],
      ),
      CropModel(
        id: '12',
        name: 'Turmeric',
        hindiName: 'हल्दी (Haldi)',
        marathiName: 'हळद (Halad)',
        season: 'Kharif',
        description:
            'Turmeric is an important spice crop with medicinal properties. Sangli in Maharashtra is known as "Turmeric City".',
        marathiDescription:
            'हळद हे महत्त्वाचे मसाला पीक असून औषधी गुणधर्म आहेत. सांगली जिल्हा "हळदीचे माहेरघर" म्हणून प्रसिद्ध आहे. हिंगोली, वाशिम भागातही हळद पिकवली जाते.',
        imageUrl: '',
        waterRequirement: 1500,
        expectedYield: '200-250 quintals/hectare (fresh)',
        marketPrice: 8500,
        soilType: 'Well-drained alluvial to red loamy',
        sowingTime: 'May - June',
        harvestTime: 'January - March',
        growingPeriod: '7-9 months',
        majorStates: ['Maharashtra', 'Telangana', 'Tamil Nadu', 'Karnataka', 'AP'],
        fertilizers: ['FYM', 'Urea', 'MOP', 'Neem cake'],
        marathiTips: ['हळदीला सावली आवश्यक - आंतरपीक घ्या', 'कंद सडण्यापासून वाचवण्यासाठी मॅन्कोझेब वापरा', 'काढणीनंतर शिजवून सुकवा'],
      ),
      CropModel(
        id: '13',
        name: 'Jowar (Sorghum)',
        hindiName: 'ज्वार',
        marathiName: 'ज्वारी (Jwari)',
        season: 'Kharif',
        description:
            'Jowar is a drought-resistant cereal crop, staple food in Maharashtra and Karnataka. Used for bhakri (flatbread).',
        marathiDescription:
            'ज्वारी हे महाराष्ट्रातील मुख्य अन्नधान्य पीक आहे. ज्वारीची भाकरी हे महाराष्ट्राचे पारंपारिक अन्न आहे. सोलापूर, अहमदनगर, पुणे भागात खरीप व रब्बी दोन्ही हंगामात ज्वारी घेतली जाते.',
        imageUrl: '',
        waterRequirement: 350,
        expectedYield: '15-20 quintals/hectare',
        marketPrice: 3180,
        soilType: 'Medium to deep black soil',
        sowingTime: 'June - July (Kharif), Oct (Rabi)',
        harvestTime: 'Oct (Kharif), Feb (Rabi)',
        growingPeriod: '90-120 days',
        majorStates: ['Maharashtra', 'Karnataka', 'Rajasthan', 'MP', 'Tamil Nadu'],
        fertilizers: ['Urea', 'DAP', 'FYM'],
        marathiTips: ['रब्बी ज्वारीसाठी मालदांडी वाण चांगला', 'खोडकिडा नियंत्रणासाठी कार्बोफ्युरॉन वापरा', 'ज्वारीला कमी पाण्यात चांगले उत्पादन मिळते'],
      ),
      CropModel(
        id: '14',
        name: 'Bajra (Pearl Millet)',
        hindiName: 'बाजरा',
        marathiName: 'बाजरी (Bajri)',
        season: 'Kharif',
        description:
            'Bajra is a drought-tolerant millet crop, important in arid regions. Rajasthan and Maharashtra are major producers.',
        marathiDescription:
            'बाजरी हे दुष्काळ सहन करणारे पीक आहे. बाजरीची भाकरी पौष्टिक अन्न म्हणून प्रसिद्ध आहे. जालना, औरंगाबाद, अहमदनगर भागात बाजरी मोठ्या प्रमाणावर पिकवली जाते.',
        imageUrl: '',
        waterRequirement: 300,
        expectedYield: '15-20 quintals/hectare',
        marketPrice: 2500,
        soilType: 'Sandy loam, light soil',
        sowingTime: 'June - July',
        harvestTime: 'September - October',
        growingPeriod: '75-90 days',
        majorStates: ['Rajasthan', 'Maharashtra', 'Gujarat', 'UP', 'Haryana'],
        fertilizers: ['Urea', 'DAP', 'FYM'],
        marathiTips: ['बाजरी कमी पाण्यातही चांगली येते', 'गवत अळीसाठी क्लोरपायरीफॉस फवारा', 'बाजरीचा कडबा पशुखाद्यासाठी चांगला'],
      ),
      CropModel(
        id: '15',
        name: 'Grapes',
        hindiName: 'अंगूर (Angoor)',
        marathiName: 'द्राक्ष (Draksha)',
        season: 'Rabi',
        description:
            'India is a major grape producer. Nashik district in Maharashtra produces 70% of India\'s grapes and is called "Wine Capital of India".',
        marathiDescription:
            'नाशिक जिल्हा भारताच्या एकूण द्राक्ष उत्पादनापैकी ७०% उत्पादन करतो. नाशिकला "भारताची वाइन राजधानी" म्हणतात. निर्यातक्षम द्राक्षांसाठी महाराष्ट्र प्रसिद्ध आहे.',
        imageUrl: '',
        waterRequirement: 600,
        expectedYield: '200-300 quintals/hectare',
        marketPrice: 3500,
        soilType: 'Well-drained sandy loam',
        sowingTime: 'Perennial (pruning Oct-Nov)',
        harvestTime: 'February - April',
        growingPeriod: 'Perennial (fruiting 120 days)',
        majorStates: ['Maharashtra', 'Karnataka', 'Tamil Nadu', 'AP'],
        fertilizers: ['FYM', 'NPK', 'Micronutrients', 'Potash'],
        marathiTips: ['ऑक्टोबर छाटणीनंतर ताबडतोब खत द्या', 'डाऊनी मिल्ड्यूसाठी मॅन्कोझेब फवारा', 'थ्रिप्ससाठी फिप्रोनिल वापरा'],
      ),
    ];
  }
}
