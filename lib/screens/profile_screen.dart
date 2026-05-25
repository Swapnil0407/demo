/// Profile screen with update profile and change password
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../services/firestore_service.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';
import '../utils/translations.dart';
import '../utils/admin_setup.dart';
import '../widgets/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isEditing = false;
  bool _noAdminExists = false;
  bool _checkingAdmin = true;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = authProvider.userModel?.name ?? '';
    _phoneController.text = authProvider.userModel?.phone ?? '';
    _locationController.text = authProvider.userModel?.location ?? '';
    _checkFirstAdmin();
  }

  Future<void> _checkFirstAdmin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // If already admin, no need to show the button
    if (auth.isAdmin) {
      if (mounted) setState(() => _checkingAdmin = false);
      return;
    }
    
    // Special handling for designated admin email
    const designatedAdminEmail = 'burungaleswapnil0407@gmail.com';
    final currentEmail = auth.firebaseUser?.email?.toLowerCase() ?? '';
    
    // If this is the designated admin email and not yet admin, show the button
    if (currentEmail == designatedAdminEmail) {
      if (mounted) {
        setState(() {
          _noAdminExists = true;
          _checkingAdmin = false;
        });
      }
      return;
    }
    
    // For other users, check if user document exists in Firestore
    final fs = FirestoreService();
    final userDoc = await fs.getUser(auth.uid!);
    
    // If no user document, show the button regardless
    if (userDoc == null) {
      if (mounted) {
        setState(() {
          _noAdminExists = true;
          _checkingAdmin = false;
        });
      }
      return;
    }
    
    // Otherwise check if any admin exists
    final exists = await fs.adminExists();
    if (mounted) {
      setState(() {
        _noAdminExists = !exists;
        _checkingAdmin = false;
      });
    }
  }

  Future<void> _becomeFirstAdmin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
            SizedBox(width: 10),
            Text('Become Admin'),
          ],
        ),
        content: const Text(
          'No admin exists in the system yet. Do you want to become the first admin?\n\nAs admin you can manage all app content and user roles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.shield, size: 18),
            label: const Text('Yes, Make Me Admin'),
            style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        final fs = FirestoreService();
        final user = auth.firebaseUser;
        
        // Check if user document exists, if not create it with admin role
        final existingUser = await fs.getUser(user!.uid);
        if (existingUser == null) {
          // Create user document with admin role
          final userModel = UserModel(
            uid: user.uid,
            name: user.displayName ?? 
                (_nameController.text.trim().isNotEmpty 
                    ? _nameController.text.trim() 
                    : 'Admin'),
            email: user.email ?? '',
            phone: _phoneController.text.trim().isNotEmpty 
                ? _phoneController.text.trim() 
                : null,
            location: _locationController.text.trim().isNotEmpty 
                ? _locationController.text.trim() 
                : null,
            photoUrl: user.photoURL,
            role: 'admin',
          );
          await fs.saveUser(userModel);
        } else {
          // User exists, just update role
          await fs.setUserRole(user.uid, 'admin');
        }
        
        await auth.refreshUser();
        if (mounted) {
          setState(() => _noAdminExists = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('🎉 You are now an Admin!'),
              backgroundColor: Colors.deepPurple,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _autoSetupAdmin() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Setting up admin account...'),
              ],
            ),
          ),
        ),
      ),
    );

    // Run setup
    final result = await AdminSetup.setupAdminAccount();

    if (!mounted) return;
    
    Navigator.pop(context); // Close loading dialog

    if (result['success'] == true) {
      // Reload auth to get updated user
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.refreshUser();
      setState(() => _noAdminExists = false);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${result['message']}'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${result['message']}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      location: _locationController.text.trim(),
    );
    setState(() => _isEditing = false);
    if (mounted) {
      final lang = Provider.of<LanguageProvider>(context, listen: false).languageCode;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.profileUpdatedSuccess.get(lang)),
          backgroundColor: AppTheme.primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        child: Text(
                          authProvider.displayName.isNotEmpty
                              ? authProvider.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ).animate().scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1, 1),
                            duration: 500.ms,
                          ),
                      const SizedBox(height: 12),
                      Text(
                        authProvider.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authProvider.firebaseUser?.email ?? '',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(_isEditing ? Icons.close : Icons.edit_rounded),
                onPressed: () => setState(() => _isEditing = !_isEditing),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile fields
                  if (_isEditing) ...[
                    _buildEditableField(
                      controller: _nameController,
                      label: AppTranslations.name.get(lang),
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    _buildEditableField(
                      controller: _phoneController,
                      label: AppTranslations.phone.get(lang),
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildEditableField(
                      controller: _locationController,
                      label: AppTranslations.location.get(lang),
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: AppTranslations.saveChanges.get(lang),
                      isLoading: authProvider.isLoading,
                      onPressed: _saveProfile,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Info cards
                  if (!_isEditing) ...[
                    _buildInfoCard(
                      icon: Icons.person_outline,
                      label: AppTranslations.name.get(lang),
                      value: authProvider.userModel?.name ?? AppTranslations.translate('Not set', 'सेट नहीं', 'सेट नाही', lang),
                    ).animate().fadeIn(delay: 100.ms),
                    _buildInfoCard(
                      icon: Icons.email_outlined,
                      label: AppTranslations.email.get(lang),
                      value: authProvider.firebaseUser?.email ?? AppTranslations.translate('Not set', 'सेट नहीं', 'सेट नाही', lang),
                    ).animate().fadeIn(delay: 200.ms),
                    _buildInfoCard(
                      icon: Icons.phone_outlined,
                      label: AppTranslations.phone.get(lang),
                      value: authProvider.userModel?.phone ?? AppTranslations.translate('Not set', 'सेट नहीं', 'सेट नाही', lang),
                    ).animate().fadeIn(delay: 300.ms),
                    _buildInfoCard(
                      icon: Icons.location_on_outlined,
                      label: AppTranslations.location.get(lang),
                      value: authProvider.userModel?.location ?? AppTranslations.translate('Not set', 'सेट नहीं', 'सेट नाही', lang),
                    ).animate().fadeIn(delay: 400.ms),
                  ],

                  const SizedBox(height: 24),

                  // Bootstrap first admin
                  if (!_checkingAdmin && _noAdminExists) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.deepPurple.shade600, Colors.deepPurple.shade400],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.admin_panel_settings_rounded,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 10),
                              Text(AppTranslations.setupAdmin.get(lang),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppTranslations.noAdminExistsMessage.get(lang),
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _becomeFirstAdmin,
                              icon: const Icon(Icons.shield),
                              label: Text(AppTranslations.becomeAdmin.get(lang)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.deepPurple,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _autoSetupAdmin,
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text('Auto Setup Admin Account'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),
                    const SizedBox(height: 16),
                  ],

                  // Settings section
                  Text(AppTranslations.settings.get(lang),
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 12),

                  // Dark mode toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: SwitchListTile(
                      title: Text(AppTranslations.darkMode.get(lang)),
                      secondary: Icon(
                        themeProvider.isDarkMode
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: AppTheme.primaryGreen,
                      ),
                      value: themeProvider.isDarkMode,
                      activeTrackColor: AppTheme.primaryGreen,
                      onChanged: (_) => themeProvider.toggleTheme(),
                    ),
                  ).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 12),

                  // Language selector
                  _buildLanguageSelector(context).animate().fadeIn(delay: 550.ms),

                  const SizedBox(height: 12),

                  // Change password
                  _buildActionCard(
                    icon: Icons.lock_outline,
                    label: AppTranslations.changePassword.get(lang),
                    onTap: () => _showChangePasswordDialog(context),
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 12),

                  // Logout
                  _buildActionCard(
                    icon: Icons.logout_rounded,
                    label: AppTranslations.logout.get(lang),
                    color: AppTheme.errorRed,
                    onTap: () async {
                      await authProvider.signOut();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      }
                    },
                  ).animate().fadeIn(delay: 700.ms),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryGreen, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    Color? color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (color ?? AppTheme.primaryGreen).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color ?? AppTheme.primaryGreen, size: 20),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 15,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return InkWell(
      onTap: () => _showLanguageDialog(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.language_rounded,
                  color: AppTheme.primaryGreen, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Language • भाषा',
                      style:
                          const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(languageProvider.currentLanguage.nativeName,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final currentLang = languageProvider.languageCode;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.language_rounded, color: AppTheme.primaryGreen),
            const SizedBox(width: 10),
            Text(AppTranslations.selectLanguage.get(currentLang)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppLanguage.values.map((lang) {
            final isSelected = languageProvider.currentLanguage == lang;
            return InkWell(
              onTap: () async {
                await languageProvider.setLanguage(lang);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(AppTranslations.languageChanged
                          .get(lang.code)),
                      backgroundColor: AppTheme.primaryGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : Colors.grey.shade400,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lang.nativeName,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16)),
                          Text(lang.englishName,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle,
                          color: AppTheme.primaryGreen, size: 24),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final lang = languageProvider.languageCode;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppTranslations.changePassword.get(lang)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: passwordController,
            obscureText: true,
            validator: Validators.validatePassword,
            decoration: InputDecoration(
              labelText: AppTranslations.newPassword.get(lang),
              prefixIcon: const Icon(Icons.lock_outline),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppTranslations.cancel.get(lang)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                final success = await authProvider
                    .changePassword(passwordController.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success
                          ? AppTranslations.passwordChangedSuccess.get(lang)
                          : AppTranslations.passwordChangeFailed.get(lang)),
                      backgroundColor:
                          success ? AppTheme.primaryGreen : AppTheme.errorRed,
                    ),
                  );
                }
              }
            },
            child: Text(AppTranslations.update.get(lang)),
          ),
        ],
      ),
    );
  }
}
