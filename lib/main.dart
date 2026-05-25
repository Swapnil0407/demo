/// AgriSmart AI - Smart Farming Companion
/// Production-ready Flutter + Firebase application
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'providers/auth_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/disease_provider.dart';
import 'providers/gallery_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/language_provider.dart';
import 'providers/static_content_provider.dart';
import 'providers/subscription_provider.dart';
import 'utils/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/soil_screen.dart';
import 'screens/crops_screen.dart';
import 'screens/disease_detection_screen.dart';
import 'screens/smart_scan_screen.dart';
import 'screens/plant_identify_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/equipment_screen.dart';
import 'screens/irrigation_screen.dart';
import 'screens/pesticides_screen.dart';
import 'screens/fertilizer_screen.dart';
import 'screens/crop_calendar_screen.dart';
import 'screens/market_screen.dart';
import 'screens/organic_screen.dart';
import 'screens/subscription_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_manage_screen.dart';
import 'screens/admin/admin_form_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/content_manage_screen.dart';
import 'screens/admin/content_form_screen.dart';
import 'screens/admin/admin_analytics_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize ThemeProvider and load saved preference
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  // Initialize LanguageProvider and load saved preference
  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(AgriSmartApp(
    themeProvider: themeProvider,
    languageProvider: languageProvider,
  ));
}

class AgriSmartApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final LanguageProvider languageProvider;

  const AgriSmartApp({
    super.key,
    required this.themeProvider,
    required this.languageProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider(create: (_) => DiseaseProvider()),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => StaticContentProvider()),
        ChangeNotifierProxyProvider<AuthProvider, SubscriptionProvider>(
          create: (_) => SubscriptionProvider(),
          update: (_, auth, sub) {
            final s = sub ?? SubscriptionProvider();
            if (auth.uid != null) {
              s.initialize(auth.uid!);
            } else {
              s.reset();
            }
            return s;
          },
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'AgriSmart AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              '/login': (context) => const LoginScreen(),
              '/signup': (context) => const SignupScreen(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/weather': (context) => const WeatherScreen(),
              '/soil': (context) => const SoilScreen(),
              '/crops': (context) => const CropsScreen(),
              '/disease': (context) => const DiseaseDetectionScreen(),
              '/smart-scan': (context) => const SmartScanScreen(),
              '/plant-identify': (context) => const PlantIdentifyScreen(),
              '/gallery': (context) => const GalleryScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/equipment': (context) => const EquipmentScreen(),
              '/irrigation': (context) => const IrrigationScreen(),
              '/pesticides': (context) => const PesticidesScreen(),
              '/fertilizer': (context) => const FertilizerScreen(),
              '/calendar': (context) => const CropCalendarScreen(),
              '/market': (context) => const MarketScreen(),
              '/organic': (context) => const OrganicScreen(),
              '/admin': (context) => const AdminDashboardScreen(),
              '/admin/users': (context) => const AdminUsersScreen(),
              '/admin/analytics': (context) => const AdminAnalyticsScreen(),
              '/subscription': (context) => const SubscriptionScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/admin/manage') {
                final cat = settings.arguments as AdminCategory;
                return MaterialPageRoute(
                  builder: (_) => AdminManageScreen(category: cat),
                );
              }
              if (settings.name == '/admin/form') {
                final args = settings.arguments as Map<String, dynamic>;
                return MaterialPageRoute(
                  builder: (_) => AdminFormScreen(
                    category: args['category'] as AdminCategory,
                    item: args['item'] as AdminItem?,
                  ),
                );
              }
              if (settings.name == '/admin/content') {
                final sec = settings.arguments as ContentSection;
                return MaterialPageRoute(
                  builder: (_) => ContentManageScreen(section: sec),
                );
              }
              if (settings.name == '/admin/content-form') {
                final args = settings.arguments as Map<String, dynamic>;
                return MaterialPageRoute(
                  builder: (_) => ContentFormScreen(
                    section: args['section'] as ContentSection,
                    card: args['card'] as ContentCard?,
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
