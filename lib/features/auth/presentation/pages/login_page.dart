import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/hive_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/logger.dart';
import '../../../../providers.dart';
import '../../data/models/user_profile_model.dart';
import '../widgets/guided_logo.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _logger = AppLogger();
  
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRememberedUser();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Load remembered user from storage
  Future<void> _loadRememberedUser() async {
    try {
      final box = Hive.box(HiveConstants.appConfigBox);
      final rememberedUserId = box.get(HiveConstants.keyRememberedUserId);
      
      if (rememberedUserId != null && rememberedUserId is String) {
        _usernameController.text = rememberedUserId;
        _rememberMe = true;
        setState(() {});
      }
    } catch (e) {
      _logger.error(
        'Failed to load remembered user',
        error: e,
        logger: 'LoginPage',
      );
    }
  }

  /// Handle login
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;

      _logger.info(
        'Login attempt',
        logger: 'LoginPage',
        context: {'username': username},
        tags: ['auth', 'login'],
      );

      // Get user profiles box
      final userBox = Hive.box<UserProfileModel>(HiveConstants.userProfilesBox);
      
      // Check if user exists
      final userProfile = userBox.get(username);

      if (userProfile == null) {
        setState(() {
          _errorMessage = 'User not found';
          _isLoading = false;
        });

        _logger.logAuth(
          'Login failed - user not found',
          userId: username,
          success: false,
        );
        return;
      }

      // Validate password (for demo, check against default)
      if (password != AppConstants.defaultPassword) {
        setState(() {
          _errorMessage = 'Invalid password';
          _isLoading = false;
        });

        _logger.logAuth(
          'Login failed - invalid password',
          userId: username,
          success: false,
        );
        return;
      }

      // Save remembered user if enabled
      final configBox = Hive.box(HiveConstants.appConfigBox);
      if (_rememberMe) {
        await configBox.put(HiveConstants.keyRememberedUserId, username);
      } else {
        await configBox.delete(HiveConstants.keyRememberedUserId);
      }

      // Update user session
      ref.read(userSessionProvider.notifier).login(
        userId: userProfile.userId,
        userName: userProfile.userName,
        preferredLanguage: userProfile.preferredLanguage,
      );

      _logger.logAuth(
        'Login successful',
        userId: username,
        success: true,
        additionalContext: {
          'userName': userProfile.userName,
          'preferredLanguage': userProfile.preferredLanguage,
        },
      );

      setState(() {
        _isLoading = false;
      });

      // Navigate to monitoring page
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/monitoring');
      }
    } catch (e, stackTrace) {
      setState(() {
        _errorMessage = 'An error occurred. Please try again.';
        _isLoading = false;
      });

      _logger.error(
        'Login error',
        error: e,
        stackTrace: stackTrace,
        logger: 'LoginPage',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Guided Logo
                    const Hero(
                      tag: 'guided_logo',
                      child: GuidedLogo(size: 120),
                    ),
                    const SizedBox(height: 16),

                    // App Title
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      'Attention Monitoring & Learning Platform',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // Demo Credentials Card
                    Card(
                      color: AppColors.primaryLight.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Demo Credentials',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Username: ${AppConstants.defaultUsername}',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              'Password: ${AppConstants.defaultPassword}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Username Field
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        hintText: 'Enter your username',
                        prefixIcon: Icon(Icons.person),
                      ),
                      enabled: !_isLoading,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icon(Icons.lock),
                      ),
                      obscureText: true,
                      enabled: !_isLoading,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Remember Me Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: _isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _rememberMe = value ?? false;
                                  });
                                },
                        ),
                        Text(
                          'Remember me',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Error Message
                    if (_errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.error),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Login Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Login'),
                    ),
                    const SizedBox(height: 24),

                    // Footer
                    Text(
                      '${AppConstants.appName} v${AppConstants.appVersion}',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
