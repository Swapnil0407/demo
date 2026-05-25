/// Sign up screen with name, email, password form
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/translations.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String _selectedRole = 'user';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (success && mounted) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else if (mounted && authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(AppTranslations.signup.get(lang)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // ── Card container ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color ??
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      // App name
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                          children: [
                            TextSpan(
                              text: 'Agri',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.headlineLarge?.color,
                              ),
                            ),
                            TextSpan(
                              text: 'Smart',
                              style: TextStyle(color: AppTheme.primaryGreen),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 6),

                      Text(
                        AppTranslations.translate(
                          'Join us for smart farming',
                          'स्मार्ट खेती के लिए जुड़ें',
                          'स्मार्ट शेतीसाठी सामील व्हा',
                          lang,
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade500,
                        ),
                      ).animate().fadeIn(delay: 300.ms),

                      const SizedBox(height: 28),

                      // ── Sign up as: role selection ──
                      Text(
                        AppTranslations.translate(
                          'Sign up as:',
                          'इस रूप में साइन अप करें:',
                          'म्हणून साइन अप करा:',
                          lang,
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedRole = 'admin'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _selectedRole == 'admin'
                                        ? AppTheme.primaryGreen
                                        : Colors.grey.shade400,
                                    width: _selectedRole == 'admin' ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.admin_panel_settings_rounded,
                                      size: 32,
                                      color: _selectedRole == 'admin'
                                          ? AppTheme.primaryGreen
                                          : Colors.grey.shade500,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppTranslations.translate('Farm Admin', 'फार्म एडमिन', 'फार्म अॅडमिन', lang),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: _selectedRole == 'admin'
                                            ? AppTheme.primaryGreen
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedRole = 'user'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _selectedRole == 'user'
                                        ? AppTheme.primaryGreen
                                        : Colors.grey.shade400,
                                    width: _selectedRole == 'user' ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.person_rounded,
                                      size: 32,
                                      color: _selectedRole == 'user'
                                          ? AppTheme.primaryGreen
                                          : Colors.grey.shade500,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppTranslations.translate('Farm User', 'फार्म उपयोगकर्ता', 'फार्म वापरकर्ता', lang),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: _selectedRole == 'user'
                                            ? AppTheme.primaryGreen
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 350.ms),

                      const SizedBox(height: 24),

                      // Full Name label + field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${AppTranslations.fullName.get(lang)} *',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        validator: Validators.validateName,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: AppTranslations.translate('Enter your name', 'अपना नाम दर्ज करें', 'तुमचे नाव प्रविष्ट करा', lang),
                          suffixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.05),

                      const SizedBox(height: 20),

                      // Email label + field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${AppTranslations.email.get(lang)} *',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                        decoration: InputDecoration(
                          hintText: 'admin@email.com',
                          suffixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                        ),
                      ).animate().fadeIn(delay: 450.ms).slideX(begin: -0.05),

                      const SizedBox(height: 20),

                      // Password label + field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${AppTranslations.password.get(lang)} *',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        validator: Validators.validatePassword,
                        decoration: InputDecoration(
                          hintText: '************',
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword
                                ? Icons.lock_outline
                                : Icons.lock_open_outlined),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                        ),
                      ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.05),

                      const SizedBox(height: 20),

                      // Confirm Password label + field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${AppTranslations.confirmPassword.get(lang)} *',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirm,
                        validator: (value) =>
                            Validators.validateConfirmPassword(
                                value, _passwordController.text),
                        decoration: InputDecoration(
                          hintText: '************',
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm
                                ? Icons.lock_outline
                                : Icons.lock_open_outlined),
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                        ),
                      ).animate().fadeIn(delay: 550.ms).slideX(begin: -0.05),

                      const SizedBox(height: 32),

                      // Sign up button
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: AppTranslations.createAccount.get(lang),
                          isLoading: authProvider.isLoading,
                          onPressed: _handleSignup,
                        ),
                      ).animate().fadeIn(delay: 600.ms),

                      const SizedBox(height: 24),

                      // Login link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppTranslations.alreadyHaveAccount.get(lang),
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              AppTranslations.login.get(lang),
                              style: TextStyle(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
