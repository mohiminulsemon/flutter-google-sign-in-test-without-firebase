import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _fadeController.forward();
  }

  Future<void> _initializeApp() async {
    try {
      // Simulate minimum splash duration for branding
      await Future.delayed(const Duration(seconds: 2));

      // Initialize Google Sign In services
      await _initializeGoogleSignIn();

      // Check existing authentication state
      final GoogleSignInAccount? currentUser = _googleSignIn.currentUser;

      // Navigate based on authentication state
      if (mounted) {
        if (currentUser != null) {
          // User is already signed in, navigate to authenticated state
          Navigator.pushReplacementNamed(context, '/authentication-screen');
        } else {
          // User needs to sign in
          Navigator.pushReplacementNamed(context, '/authentication-screen');
        }
      }
    } catch (error) {
      // Handle initialization errors gracefully
      if (mounted) {
        _handleInitializationError(error);
      }
    }
  }

  Future<void> _initializeGoogleSignIn() async {
    try {
      // Validate platform configuration
      if (kIsWeb) {
        // Web platform - ensure proper configuration
        await _validateWebConfiguration();
      } else {
        // Mobile platforms - validate native configuration
        await _validateMobileConfiguration();
      }

      // Initialize Google Sign In
      await _googleSignIn.signInSilently();
    } catch (error) {
      // Log error but don't block app initialization
      debugPrint('Google Sign In initialization error: $error');
      rethrow;
    }
  }

  Future<void> _validateWebConfiguration() async {
    // Web-specific validation
    // In production, this would check for proper OAuth client configuration
    await Future.delayed(const Duration(milliseconds: 100));
  }

  Future<void> _validateMobileConfiguration() async {
    // Mobile-specific validation
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Validate iOS URL schemes and Info.plist configuration
      await _validateiOSConfiguration();
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // Validate Android SHA-1 fingerprints and Google Services
      await _validateAndroidConfiguration();
    }
  }

  Future<void> _validateiOSConfiguration() async {
    // iOS configuration validation
    // In production, this would verify Info.plist URL schemes
    await Future.delayed(const Duration(milliseconds: 100));
  }

  Future<void> _validateAndroidConfiguration() async {
    // Android configuration validation
    // In production, this would check Google Play Services availability
    await Future.delayed(const Duration(milliseconds: 100));
  }

  void _handleInitializationError(dynamic error) {
    String errorMessage = 'Initialization failed';

    if (error.toString().contains('configuration')) {
      errorMessage =
          'Platform configuration error. Please check developer settings.';
    } else if (error.toString().contains('network')) {
      errorMessage = 'Network connection required for authentication services.';
    } else if (error.toString().contains('play services')) {
      errorMessage = 'Google Play Services required. Please install or update.';
    }

    // Show error dialog and navigate to authentication screen
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Initialization Error',
            style: AppTheme.lightTheme.textTheme.titleLarge,
          ),
          content: Text(
            errorMessage,
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(
                    context, '/authentication-screen');
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.lightTheme.colorScheme.surface,
                AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.95),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Branding Section
              Expanded(
                flex: 3,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeAnimation.value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Flutter Logo
                            Container(
                              width: 25.w,
                              height: 25.w,
                              decoration: BoxDecoration(
                                color: AppTheme.googleBlue,
                                borderRadius: BorderRadius.circular(4.w),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.shadow,
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: CustomIconWidget(
                                  iconName: 'flutter_dash',
                                  color: AppTheme.surfaceWhite,
                                  size: 12.w,
                                ),
                              ),
                            ),
                            SizedBox(height: 3.h),
                            // App Title
                            Text(
                              'Google Sign In Tester',
                              style: AppTheme
                                  .lightTheme.textTheme.headlineMedium
                                  ?.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 1.h),
                            // App Subtitle
                            Text(
                              'Authentication Testing Made Simple',
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Loading Section
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Loading Indicator
                    SizedBox(
                      width: 8.w,
                      height: 8.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.googleBlue,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // Loading Text
                    AnimatedBuilder(
                      animation: _fadeAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _fadeAnimation.value * 0.8,
                          child: Text(
                            'Initializing Google Services...',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Footer Section
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value * 0.6,
                      child: Column(
                        children: [
                          Text(
                            'Powered by Flutter & Google Sign In',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color:
                                  AppTheme.textSecondary.withValues(alpha: 0.8),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            'v1.0.0',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color:
                                  AppTheme.textSecondary.withValues(alpha: 0.6),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
