/// App translations for English, Hindi, and Marathi
library;

class AppTranslations {
  // Helper method for dynamic translations
  static String translate(String english, String hindi, String marathi,String languageCode) {
    switch (languageCode) {
      case 'hi':
        return hindi;
      case 'mr':
        return marathi;
      case 'en':
      default:
        return english;
    }
  }

  // Common
  static const home = _Translation(
    en: 'Home',
    hi: 'होम',
    mr: 'मुख्यपृष्ठ',
  );

  static const profile = _Translation(
    en: 'Profile',
    hi: 'प्रोफ़ाइल',
    mr: 'प्रोफाइल',
  );

  static const settings = _Translation(
    en: 'Settings',
    hi: 'सेटिंग्स',
    mr: 'सेटिंग्ज',
  );

  static const language = _Translation(
    en: 'Language',
    hi: 'भाषा',
    mr: 'भाषा',
  );

  static const darkMode = _Translation(
    en: 'Dark Mode',
    hi: 'डार्क मोड',
    mr: 'डार्क मोड',
  );

  static const logout = _Translation(
    en: 'Logout',
    hi: 'लॉगआउट',
    mr: 'बाहेर पडा',
  );

  static const cancel = _Translation(
    en: 'Cancel',
    hi: 'रद्द करें',
    mr: 'रद्द करा',
  );

  static const save = _Translation(
    en: 'Save',
    hi: 'सहेजें',
    mr: 'जतन करा',
  );

  static const delete = _Translation(
    en: 'Delete',
    hi: 'हटाएं',
    mr: 'हटवा',
  );

  static const edit = _Translation(
    en: 'Edit',
    hi: 'संपादित करें',
    mr: 'संपादित करा',
  );

  static const search = _Translation(
    en: 'Search',
    hi: 'खोजें',
    mr: 'शोधा',
  );

  // Dashboard
  static const dashboard = _Translation(
    en: 'Dashboard',
    hi: 'डैशबोर्ड',
    mr: 'डॅशबोर्ड',
  );

  static const welcomeBack = _Translation(
    en: 'Welcome Back',
    hi: 'वापस स्वागत है',
    mr: 'पुन्हा स्वागत आहे',
  );

  static const smartFarmingTools = _Translation(
    en: 'Smart Farming Tools',
    hi: 'स्मार्ट खेती उपकरण',
    mr: 'स्मार्ट शेती साधने',
  );

  static const knowledgeCenter = _Translation(
    en: 'Knowledge Center',
    hi: 'ज्ञान केंद्र',
    mr: 'ज्ञान केंद्र',
  );

  static const farmManagement = _Translation(
    en: 'Farm Management',
    hi: 'फार्म प्रबंधन',
    mr: 'शेती व्यवस्थापन',
  );

  static const marketPlace = _Translation(
    en: 'Market & Resources',
    hi: 'बाजार और संसाधन',
    mr: 'बाजार आणि संसाधने',
  );

  // Features
  static const weather = _Translation(
    en: 'Weather',
    hi: 'मौसम',
    mr: 'हवामान',
  );

  static const soilAnalysis = _Translation(
    en: 'Soil Analysis',
    hi: 'मिट्टी विश्लेषण',
    mr: 'माती विश्लेषण',
  );

  static const crops = _Translation(
    en: 'Crops',
    hi: 'फसलें',
    mr: 'पिके',
  );

  static const diseaseDetection = _Translation(
    en: 'Disease Detection',
    hi: 'रोग पहचान',
    mr: 'रोग ओळख',
  );

  static const equipment = _Translation(
    en: 'Equipment',
    hi: 'उपकरण',
    mr: 'उपकरणे',
  );

  static const irrigation = _Translation(
    en: 'Irrigation',
    hi: 'सिंचाई',
    mr: 'सिंचन',
  );

  static const pesticides = _Translation(
    en: 'Pesticides',
    hi: 'कीटनाशक',
    mr: 'कीटकनाशक',
  );

  static const fertilizer = _Translation(
    en: 'Fertilizer',
    hi: 'उर्वरक',
    mr: 'खत',
  );

  static const cropCalendar = _Translation(
    en: 'Crop Calendar',
    hi: 'फसल कैलेंडर',
    mr: 'पीक कॅलेंडर',
  );

  static const market = _Translation(
    en: 'Market Prices',
    hi: 'बाजार मूल्य',
    mr: 'बाजार भाव',
  );

  static const organicFarming = _Translation(
    en: 'Organic Farming',
    hi: 'जैविक खेती',
    mr: 'सेंद्रिय शेती',
  );

  static const gallery = _Translation(
    en: 'Gallery',
    hi: 'गैलरी',
    mr: 'गॅलरी',
  );

  // Dashboard Sections
  static const quickActions = _Translation(
    en: 'Quick Actions',
    hi: 'त्वरित क्रियाएँ',
    mr: 'द्रुत क्रिया',
  );

  static const cropAndSoil = _Translation(
    en: 'Crop & Soil',
    hi: 'फसल और मिट्टी',
    mr: 'पीक आणि माती',
  );

  static const inputsAndProtection = _Translation(
    en: 'Inputs & Protection',
    hi: 'इनपुट और सुरक्षा',
    mr: 'निवेश आणि संरक्षण',
  );

  static const marketAndResources = _Translation(
    en: 'Market & Resources',
    hi: 'बाजार और संसाधन',
    mr: 'बाजार आणि संसाधने',
  );

  static const farmingTips = _Translation(
    en: 'Farming Tips',
    hi: 'खेती के टिप्स',
    mr: 'शेती टिप्स',
  );

  static const greatDayForFarming = _Translation(
    en: 'Great day for farming!',
    hi: 'खेती के लिए शानदार दिन!',
    mr: 'शेतीसाठी उत्तम दिवस!',
  );

  static const yourSmartFarmingAssistant = _Translation(
    en: 'Your smart farming assistant is ready',
    hi: 'आपका स्मार्ट खेती सहायक तैयार है',
    mr: 'तुमचा स्मार्ट शेती सहाय्यक तयार आहे',
  );

  static const exploreSmartFarmingFeatures = _Translation(
    en: 'Explore smart farming features below',
    hi: 'नीचे स्मार्ट खेती सुविधाओं का अन्वेषण करें',
    mr: 'खाली स्मार्ट शेती वैशिष्ट्ये एक्सप्लोर करा',
  );

  // Bottom Navigation
  static const explore = _Translation(
    en: 'Explore',
    hi: 'एक्सप्लोर',
    mr: 'एक्सप्लोर',
  );

  static const activity = _Translation(
    en: 'Activity',
    hi: 'गतिविधि',
    mr: 'क्रियाकलाप',
  );

  // Admin
  static const adminPanel = _Translation(
    en: 'Admin Panel',
    hi: 'प्रशासन पैनल',
    mr: 'प्रशासन पॅनेल',
  );

  static const manageUsers = _Translation(
    en: 'Manage Users',
    hi: 'उपयोगकर्ता प्रबंधन',
    mr: 'वापरकर्ते व्यवस्थापन',
  );

  static const manageContent = _Translation(
    en: 'Manage Content',
    hi: 'सामग्री प्रबंधन',
    mr: 'सामग्री व्यवस्थापन',
  );

  static const admin = _Translation(
    en: 'Admin',
    hi: 'प्रशासक',
    mr: 'प्रशासक',
  );

  static const user = _Translation(
    en: 'User',
    hi: 'उपयोगकर्ता',
    mr: 'वापरकर्ता',
  );

  static const makeAdmin = _Translation(
    en: 'Make Admin',
    hi: 'प्रशासक बनाएं',
    mr: 'प्रशासक बनवा',
  );

  static const removeAdmin = _Translation(
    en: 'Remove Admin',
    hi: 'प्रशासक हटाएं',
    mr: 'प्रशासक काढा',
  );

  // Profile
  static const name = _Translation(
    en: 'Name',
    hi: 'नाम',
    mr: 'नाव',
  );

  static const email = _Translation(
    en: 'Email',
    hi: 'ईमेल',
    mr: 'ईमेल',
  );

  static const phone = _Translation(
    en: 'Phone',
    hi: 'फोन',
    mr: 'फोन',
  );

  static const location = _Translation(
    en: 'Location',
    hi: 'स्थान',
    mr: 'स्थान',
  );

  static const changePassword = _Translation(
    en: 'Change Password',
    hi: 'पासवर्ड बदलें',
    mr: 'पासवर्ड बदला',
  );

  static const updateProfile = _Translation(
    en: 'Update Profile',
    hi: 'प्रोफ़ाइल अपडेट करें',
    mr: 'प्रोफाइल अपडेट करा',
  );

  static const saveChanges = _Translation(
    en: 'Save Changes',
    hi: 'परिवर्तन सहेजें',
    mr: 'बदल जतन करा',
  );

  // Auth
  static const login = _Translation(
    en: 'Login',
    hi: 'लॉगिन',
    mr: 'लॉगिन',
  );

  static const signup = _Translation(
    en: 'Sign Up',
    hi: 'साइन अप',
    mr: 'साइन अप',
  );

  static const password = _Translation(
    en: 'Password',
    hi: 'पासवर्ड',
    mr: 'पासवर्ड',
  );

  static const forgotPassword = _Translation(
    en: 'Forgot Password?',
    hi: 'पासवर्ड भूल गए?',
    mr: 'पासवर्ड विसरलात?',
  );

  static const dontHaveAccount = _Translation(
    en: "Don't have an account?",
    hi: 'खाता नहीं है?',
    mr: 'खाते नाही?',
  );

  static const alreadyHaveAccount = _Translation(
    en: 'Already have an account?',
    hi: 'पहले से खाता है?',
    mr: 'आधीपासून खाते आहे?',
  );

  // Messages
  static const profileUpdatedSuccess = _Translation(
    en: 'Profile updated successfully!',
    hi: 'प्रोफ़ाइल सफलतापूर्वक अपडेट किया गया!',
    mr: 'प्रोफाइल यशस्वीरित्या अपडेट केले!',
  );

  static const passwordChangedSuccess = _Translation(
    en: 'Password changed successfully!',
    hi: 'पासवर्ड सफलतापूर्वक बदल दिया गया!',
    mr: 'पासवर्ड यशस्वीरित्या बदलला!',
  );

  static const passwordChangeFailed = _Translation(
    en: 'Failed to change password',
    hi: 'पासवर्ड बदलने में विफल',
    mr: 'पासवर्ड बदलण्यात अयशस्वी',
  );

  static const newPassword = _Translation(
    en: 'New Password',
    hi: 'नया पासवर्ड',
    mr: 'नवीन पासवर्ड',
  );

  static const update = _Translation(
    en: 'Update',
    hi: 'अपडेट करें',
    mr: 'अपडेट करा',
  );

  static const logoutConfirmation = _Translation(
    en: 'Are you sure you want to logout?',
    hi: 'क्या आप वाकई लॉगआउट करना चाहते हैं?',
    mr: 'तुम्हाला खरोखर लॉगआउट करायचे आहे का?',
  );

  // Language Selection
  static const selectLanguage = _Translation(
    en: 'Select Language',
    hi: 'भाषा चुनें',
    mr: 'भाषा निवडा',
  );

  static const languageChanged = _Translation(
    en: 'Language changed successfully!',
    hi: 'भाषा सफलतापूर्वक बदल दी गई!',
    mr: 'भाषा यशस्वीरित्या बदलली!',
  );

  // Admin Setup
  static const setupAdmin = _Translation(
    en: 'Setup Admin',
    hi: 'व्यवस्थापक सेटअप करें',
    mr: 'प्रशासक सेटअप करा',
  );

  static const becomeAdmin = _Translation(
    en: 'Become Admin',
    hi: 'व्यवस्थापक बनें',
    mr: 'प्रशासक बना',
  );

  static const noAdminExistsMessage = _Translation(
    en: 'No admin exists yet. Become the first admin to manage app content, users, and settings.',
    hi: 'अभी तक कोई व्यवस्थापक मौजूद नहीं है। ऐप सामग्री, उपयोगकर्ताओं और सेटिंग्स को प्रबंधित करने के लिए पहले व्यवस्थापक बनें।',
    mr: 'अजून कोणताही प्रशासक अस्तित्वात नाही. अॅप सामग्री, वापरकर्ते आणि सेटिंग्ज व्यवस्थापित करण्यासाठी पहिले प्रशासक बना.',
  );

  // Auth & User - Additional
  static const guestUser = _Translation(
    en: 'Guest User',
    hi: 'अतिथि उपयोगकर्ता',
    mr: 'अतिथी वापरकर्ता',
  );

  static const signInToUnlock = _Translation(
    en: 'Sign in to unlock all features',
    hi: 'सभी सुविधाओं को अनलॉक करने के लिए साइन इन करें',
    mr: 'सर्व वैशिष्ट्ये अनलॉक करण्यासाठी साइन इन करा',
  );

  static const createAccount = _Translation(
    en: 'Create Your Account',
    hi: 'अपना खाता बनाएं',
    mr: 'तुमचे खाते तयार करा',
  );

  static const confirmPassword = _Translation(
    en: 'Confirm Password',
    hi: 'पासवर्ड की पुष्टि करें',
    mr: 'पासवर्ड पुष्टी करा',
  );

  static const fullName = _Translation(
    en: 'Full Name',
    hi: 'पूरा नाम',
    mr: 'पूर्ण नाव',
  );

  static const signInWithGoogle = _Translation(
    en: 'Sign in with Google',
    hi: 'Google के साथ साइन इन करें',
    mr: 'Google सह साइन इन करा',
  );

  // Drawer Menu Items
  static const soilInfo = _Translation(
    en: 'Soil Info',
    hi: 'मिट्टी की जानकारी',
    mr: 'माती माहिती',
  );

  static const cropsAndSeeds = _Translation(
    en: 'Crops & Seeds',
    hi: 'फसलें और बीज',
    mr: 'पिके आणि बियाणे',
  );

  static const imageGallery = _Translation(
    en: 'Image Gallery',
    hi: 'छवि गैलरी',
    mr: 'प्रतिमा गॅलरी',
  );
}

class _Translation {
  final String en;
  final String hi;
  final String mr;

  const _Translation({
    required this.en,
    required this.hi,
    required this.mr,
  });

  String get(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return hi;
      case 'mr':
        return mr;
      case 'en':
      default:
        return en;
    }
  }
}
