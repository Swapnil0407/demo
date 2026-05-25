/// Custom drawer with profile section and navigation
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';
import '../utils/translations.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Drawer(
      child: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  child: authProvider.isAuthenticated
                      ? Text(
                          authProvider.displayName.isNotEmpty
                              ? authProvider.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.person_outline,
                          size: 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  authProvider.isAuthenticated
                      ? authProvider.displayName
                      : AppTranslations.guestUser.get(lang),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  authProvider.isAuthenticated
                      ? (authProvider.firebaseUser?.email ?? '')
                      : AppTranslations.signInToUnlock.get(lang),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.dashboard_rounded,
                  title: AppTranslations.dashboard.get(lang),
                  onTap: () => Navigator.pop(context),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.cloud_rounded,
                  title: AppTranslations.weather.get(lang),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/weather');
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.terrain_rounded,
                  title: AppTranslations.soilInfo.get(lang),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/soil');
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.eco_rounded,
                  title: AppTranslations.cropsAndSeeds.get(lang),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/crops');
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.camera_alt_rounded,
                  title: AppTranslations.diseaseDetection.get(lang),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/disease');
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.photo_library_rounded,
                  title: AppTranslations.imageGallery.get(lang),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/gallery');
                  },
                ),
                const Divider(),

                // Show Login/Signup for guests (web), Profile/Logout for authenticated
                if (!authProvider.isAuthenticated) ...[
                  _buildMenuItem(
                    context,
                    icon: Icons.login_rounded,
                    title: AppTranslations.login.get(lang),
                    color: AppTheme.primaryGreen,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/login');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.person_add_rounded,
                    title: AppTranslations.signup.get(lang),
                    color: AppTheme.primaryGreen,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/signup');
                    },
                  ),
                ] else ...[
                  _buildMenuItem(
                    context,
                    icon: Icons.person_rounded,
                    title: AppTranslations.profile.get(lang),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/profile');
                    },
                  ),
                  if (authProvider.isAdmin)
                    _buildMenuItem(
                      context,
                      icon: Icons.admin_panel_settings_rounded,
                      title: AppTranslations.adminPanel.get(lang),
                      color: Colors.deepPurple,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/admin');
                      },
                    ),
                ],

                // Dark Mode Toggle
                SwitchListTile(
                  secondary: Icon(
                    themeProvider.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                  title: Text(AppTranslations.darkMode.get(lang)),
                  value: themeProvider.isDarkMode,
                  activeTrackColor: AppTheme.primaryGreen,
                  onChanged: (_) => themeProvider.toggleTheme(),
                ),

                if (authProvider.isAuthenticated) ...[
                  const Divider(),
                  _buildMenuItem(
                    context,
                    icon: Icons.logout_rounded,
                    title: AppTranslations.logout.get(lang),
                    color: AppTheme.errorRed,
                    onTap: () async {
                      Navigator.pop(context);
                      await authProvider.signOut();
                      if (context.mounted) {
                        if (kIsWeb) {
                          Navigator.pushNamedAndRemoveUntil(
                            context, '/dashboard', (route) => false);
                        } else {
                          Navigator.pushNamedAndRemoveUntil(
                            context, '/login', (route) => false);
                        }
                      }
                    },
                  ),
                ],
              ],
            ),
          ),

          // App version
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'AgriSmart AI v1.0.0',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    Color? color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primaryGreen),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
