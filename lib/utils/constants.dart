/// App-wide constants for AgriSmart AI
library;

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'AgriSmart AI';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Smart Farming, Better Yields';

  // API Keys (Replace with your own)
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String openWeatherBaseUrl ='https://api.openweathermap.org/data/2.5';
  
  // Google Gemini AI API Key (FREE — Get from: https://aistudio.google.com/apikey)
  static const String geminiApiKey = 'AIzaSyCq2z2-IyTp5Pru3XmdieBVUZOdh7LDwAE';
  // Single source of truth for Gemini model — must match GEMINI_DEFAULT_MODEL in functions/index.js
  static const String geminiModel = 'gemini-2.0-flash';

  // Firebase Collections — Core
  static const String usersCollection = 'users';
  static const String scansCollection = 'scans';
  static const String cropsCollection = 'crops';
  static const String soilsCollection = 'soils';
  static const String equipmentCollection = 'equipment';
  static const String irrigationCollection = 'irrigation';
  static const String pesticidesCollection = 'pesticides';
  static const String fertilizersCollection = 'fertilizers';
  static const String organicCollection = 'organic';

  // Firebase Collections — Monetization & SaaS
  static const String subscriptionsCollection = 'subscriptions';
  static const String subscriptionPlansCollection = 'subscription_plans';
  static const String revenueEventsCollection = 'revenue_events';

  // Firebase Collections — Market & Weather
  static const String marketPricesCollection = 'market_prices';
  static const String weatherCacheCollection = 'weather_cache';

  // Firebase Collections — Admin Content
  static const String adminContentCollection = 'admin_content';
  static const String bannersCollection = 'banners';

  // Quota
  static const int freeScansPerDay = 5;
  static const int geminiDailyQuota = 1500;

  // Storage Paths
  static const String profileImagesPath = 'profile_images';
  static const String scanImagesPath = 'scan_images';

  // Shared Preferences Keys
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String isDarkModeKey = 'is_dark_mode';
  static const String userIdKey = 'user_id';
  static const String subscriptionCacheKey = 'subscription_cache';
  static const String scansUsedTodayKey = 'scans_used_today';
  static const String lastScanDateKey = 'last_scan_date';

  // Animation Durations
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 600);
  static const Duration pageTransitionDuration = Duration(milliseconds: 400);

  // Lottie Animation URLs (free public animations)
  static const String farmingAnimation =
      'https://lottie.host/embed/dbdb2d92-25a0-4437-8a23-cecf27e0cbe3/Uh7YR7zKoF.json';
  static const String weatherAnimation =
      'https://lottie.host/embed/0ae90fdb-85f1-4150-a100-91b18015e7a3/2FPmkiJjlr.json';
  static const String plantAnimation =
      'https://lottie.host/embed/a09e53df-35e3-4a57-b637-53cfb51d964f/bxRZ4w3wBG.json';
  static const String loadingAnimation =
      'https://lottie.host/embed/d7575be6-5bed-4a6a-a036-b85a5ce10756/W5ZyMFswVX.json';

  // Default Location (India)
  static const double defaultLatitude = 20.5937;
  static const double defaultLongitude = 78.9629;
}
