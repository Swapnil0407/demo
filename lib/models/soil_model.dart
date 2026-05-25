/// Soil information model with Indian soil types
library;

class SoilModel {
  final String id;
  final String name;
  final String hindiName;
  final String marathiName;
  final String description;
  final String marathiDescription;
  final double phMin;
  final double phMax;
  final String color;
  final List<String> bestCrops;
  final List<String> fertilizers;
  final List<String> characteristics;
  final List<String> regions;
  final String imageUrl;
  final List<String> marathiTips;

  SoilModel({
    required this.id,
    required this.name,
    required this.hindiName,
    this.marathiName = '',
    required this.description,
    this.marathiDescription = '',
    required this.phMin,
    required this.phMax,
    required this.color,
    required this.bestCrops,
    required this.fertilizers,
    required this.characteristics,
    required this.regions,
    this.imageUrl = '',
    this.marathiTips = const [],
  });

  String get phRange => '${phMin.toStringAsFixed(1)} - ${phMax.toStringAsFixed(1)}';

  /// Get all Indian soil types
  static List<SoilModel> getAllSoils() {
    return [
      SoilModel(
        id: '1',
        name: 'Alluvial Soil',
        hindiName: 'जलोढ़ मिट्टी',
        marathiName: 'गाळाची माती',
        description:
            'Most widespread and important soil of India, found in river valleys and deltas. Very fertile and suitable for intensive agriculture.',
        marathiDescription: 'भारतातील सर्वात पसरलेली आणि महत्त्वाची माती. नदीच्या खोऱ्यात आणि त्रिभुज प्रदेशात आढळते. अत्यंत सुपीक आणि शेतीसाठी उत्तम.',
        marathiTips: ['या मातीत तांदूळ, गहू, ऊस उत्तम पिकतात', 'दरवर्षी पुराने माती नूतनीकरण होते', 'सेंद्रिय खत वापरून उत्पादन वाढवा'],
        phMin: 6.5,
        phMax: 8.4,
        color: 'Light grey to ash grey',
        bestCrops: ['Rice', 'Wheat', 'Sugarcane', 'Maize', 'Pulses', 'Vegetables'],
        fertilizers: ['NPK', 'Urea', 'DAP', 'Organic manure'],
        characteristics: [
          'Rich in potash and lime',
          'Highly fertile',
          'Easy to plough',
          'Good water retention',
          'Renewed every year by floods',
        ],
        regions: ['Indo-Gangetic plains', 'Punjab', 'Haryana', 'UP', 'Bihar', 'West Bengal'],
      ),
      SoilModel(
        id: '2',
        name: 'Black Soil (Regur)',
        hindiName: 'काली मिट्टी (रेगुर)',
        marathiName: 'काळी माती (रेगूर)',
        description:
            'Also known as black cotton soil or Regur soil. Formed from volcanic basalt rock. Extremely retentive of moisture.',
        marathiDescription: 'काळी कापूस माती किंवा रेगूर माती म्हणूनही ओळखली जाते. ज्वालामुखी बेसॉल्ट खडकापासून तयार झालेली. ओलावा टिकवून ठेवण्याची क्षमता अत्यंत जास्त.',
        marathiTips: ['कापूस, ऊस, ज्वारी यासाठी उत्तम', 'उन्हाळ्यात माती फुटते - खोल नांगरणी करा', 'पावसाळ्यात पाणी साचू देऊ नका'],
        phMin: 7.2,
        phMax: 8.5,
        color: 'Deep black to grey',
        bestCrops: ['Cotton', 'Sugarcane', 'Wheat', 'Jowar', 'Sunflower', 'Linseed'],
        fertilizers: ['Organic manure', 'SSP', 'MOP', 'Lime'],
        characteristics: [
          'Self-ploughing nature (swells when wet, cracks when dry)',
          'Rich in iron, lime, calcium, magnesium',
          'Highly moisture retentive',
          'Sticky when wet',
          'Develops deep cracks in summer',
        ],
        regions: ['Maharashtra', 'Gujarat', 'MP', 'Karnataka', 'AP', 'Tamil Nadu'],
      ),
      SoilModel(
        id: '3',
        name: 'Red Soil',
        hindiName: 'लाल मिट्टी',
        marathiName: 'तांबडी माती',
        description:
            'Formed due to weathering of crystalline and metamorphic rocks. Red color due to iron oxide content.',
        marathiDescription: 'स्फटिकीय आणि रूपांतरित खडकांच्या विदारणामुळे तयार. लोह ऑक्साइडमुळे तांबडा रंग येतो. नायट्रोजन आणि ह्युमसची कमतरता.',
        marathiTips: ['सेंद्रिय खत मिसळून नायट्रोजन भरपाई करा', 'भुईमूग, बाजरी या पिकांसाठी चांगली', 'चुना वापरून आम्लता कमी करा'],
        phMin: 6.0,
        phMax: 7.5,
        color: 'Red to yellow',
        bestCrops: ['Groundnut', 'Millets', 'Tobacco', 'Potatoes', 'Oilseeds'],
        fertilizers: ['NPK fertilizers', 'Lime', 'Organic matter', 'Green manure'],
        characteristics: [
          'Rich in iron and aluminium',
          'Deficient in nitrogen and humus',
          'Porous and friable',
          'Well-drained',
          'Sandy to clayey texture',
        ],
        regions: ['Tamil Nadu', 'Karnataka', 'Odisha', 'Chhattisgarh', 'Jharkhand'],
      ),
      SoilModel(
        id: '4',
        name: 'Laterite Soil',
        hindiName: 'लैटेराइट मिट्टी',
        marathiName: 'जांभ्या माती (लॅटेराइट)',
        description:
            'Formed in tropical and subtropical climate with heavy rainfall. Due to intense leaching, silica is removed and iron/aluminium oxides remain.',
        marathiDescription: 'उष्णकटिबंधीय हवामानात जास्त पावसामुळे तयार. तीव्र विसर्जनामुळे सिलिका नाहीसा होतो आणि लोह/अॅल्युमिनियम ऑक्साइड राहतात.',
        marathiTips: ['चहा, कॉफी, काजू चांगले पिकतात', 'भरपूर सेंद्रिय खत लागते', 'चुना वापरून आम्लता नियंत्रित करा'],
        phMin: 5.0,
        phMax: 6.5,
        color: 'Brick red to brownish red',
        bestCrops: ['Tea', 'Coffee', 'Rubber', 'Cashew', 'Coconut', 'Arecanut'],
        fertilizers: ['Heavy organic manure', 'Lime', 'Rock phosphate', 'Green manure'],
        characteristics: [
          'Rich in iron and aluminium',
          'Poor in nitrogen, phosphorus, potassium',
          'Acidic in nature',
          'Highly leached',
          'Becomes hard when exposed to air',
        ],
        regions: ['Kerala', 'Karnataka', 'Goa', 'NE states', 'Western Ghats'],
      ),
      SoilModel(
        id: '5',
        name: 'Desert (Arid) Soil',
        hindiName: 'मरुस्थलीय मिट्टी',
        marathiName: 'वाळवंटी माती',
        description:
            'Found in arid and semi-arid regions with sparse vegetation. Sandy texture with low moisture content.',
        marathiDescription: 'कोरड्या आणि अर्ध-कोरड्या प्रदेशात विरळ वनस्पतींसह आढळते. वाळूमिश्रित पोत आणि कमी ओलावा.',
        marathiTips: ['ठिबक सिंचन वापरणे आवश्यक', 'बाजरी, गवार, मूग यासाठी योग्य', 'जिप्सम वापरून क्षारता कमी करा'],
        phMin: 7.5,
        phMax: 9.0,
        color: 'Red to brown',
        bestCrops: ['Bajra', 'Jowar', 'Mustard', 'Guar', 'Moong', 'Barley'],
        fertilizers: ['NPK', 'Organic manure', 'Gypsum', 'Zinc'],
        characteristics: [
          'High sand content (90-95%)',
          'Low moisture and humus',
          'Rich in phosphate and calcium',
          'Poor in nitrogen',
          'Low water retention',
        ],
        regions: ['Rajasthan', 'Gujarat', 'Haryana', 'Punjab (parts)'],
      ),
      SoilModel(
        id: '6',
        name: 'Mountain Soil',
        hindiName: 'पर्वतीय मिट्टी',
        marathiName: 'डोंगरी माती',
        description:
            'Found in hill slopes with varying characteristics based on altitude. Rich in humus but deficient in potash.',
        marathiDescription: 'डोंगरउतारांवर आढळणारी माती. उंचीनुसार वैशिष्ट्ये बदलतात. ह्युमसमध्ये समृद्ध पण पोटॅशमध्ये कमतरता.',
        marathiTips: ['चहा, सफरचंद, मसाल्यांसाठी उत्तम', 'सेंद्रिय खत आणि गांडूळ खत वापरा', 'ढाळावर सपाटीकरण करून शेती करा'],
        phMin: 5.0,
        phMax: 6.5,
        color: 'Dark brown to black',
        bestCrops: ['Tea', 'Apple', 'Rice', 'Maize', 'Wheat', 'Barley', 'Spices'],
        fertilizers: ['Lime', 'MOP', 'Organic matter', 'Vermicompost'],
        characteristics: [
          'Rich in humus and organic matter',
          'Acidic and less fertile at higher altitudes',
          'Deficient in potash and lime',
          'Silty loam to loam texture',
          'Varies with altitude',
        ],
        regions: ['J&K', 'Himachal Pradesh', 'Uttarakhand', 'NE India', 'Nilgiris'],
      ),
    ];
  }
}
