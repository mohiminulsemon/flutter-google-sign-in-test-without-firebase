
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/authentication_status_widget.dart';
import './widgets/developer_info_widget.dart';
import './widgets/google_sign_in_button_widget.dart';
import './widgets/sign_out_button_widget.dart';
import './widgets/user_info_card_widget.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({Key? key}) : super(key: key);

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '325813795798-1u4b3ro2nk59tdf1p388vghomduadkbp.apps.googleusercontent.com',
    scopes: [
      'email',
      'profile',
    ],
  );

  GoogleSignInAccount? _currentUser;
  String? _accessToken;
  String? _idToken;
  bool _isLoading = false;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _initializeGoogleSignIn();
  }

Future<void> _initializeGoogleSignIn() async {
    try {
      _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
        if (mounted) {
          setState(() {
            _currentUser = account;
          });
        }
      });

      final GoogleSignInAccount? account = await _googleSignIn.signInSilently();
      if (account != null && mounted) {
        await _getAuthTokens(account);


      }
    } catch (error, stack) {
      debugPrint("❌ [GoogleSignIn] Initialization failed: $error");
      debugPrint(stack.toString());
      _showErrorMessage('Failed to initialize Google Sign In: $error');
    }
  }

  Future<void> _handleSignIn() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      debugPrint("🔑 [GoogleSignIn] Attempting to sign in...");
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      debugPrint("🔑 [GoogleSignIn] Account: $account");
      if (account != null) {
        await _getAuthTokens(account);
        debugPrint("✔️ [GoogleSignIn] Account: ${account}");
        _showSuccessMessage(
          '✅ Signed in as ${account.displayName ?? account.email}',
        );
        debugPrint("✔️ [GoogleSignIn] Success: ${account.email}");
      } else {
        _showErrorMessage('Sign in was cancelled');
        debugPrint("⚠️ [GoogleSignIn] User cancelled sign in");
      }
    } catch (error, stack) {
      debugPrint("❌ [GoogleSignIn] Sign in error: $error");
      debugPrint(stack.toString());

      String errorMessage;
      if (error.toString().contains('network_error')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (error.toString().contains('sign_in_canceled')) {
        errorMessage = 'Sign in was cancelled';
      } else if (error.toString().contains('sign_in_failed')) {
        errorMessage = 'Sign in failed. Please try again.';
      } else {
        errorMessage = 'Sign in failed: $error';
      }

      _showErrorMessage(errorMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _getAuthTokens(GoogleSignInAccount account) async {
    try {
      final GoogleSignInAuthentication auth = await account.authentication;
      if (mounted) {
        setState(() {
          _accessToken = auth.accessToken;
          _idToken = auth.idToken;
           debugPrint("🔑 [GoogleSignIn] AccessToken: ${auth.accessToken}");
          debugPrint("🔑 [GoogleSignIn] IdToken: ${auth.idToken}");
        });

        
        if (_idToken != null) {
          await _sendIdTokenToBackend(_idToken!);
        }
      }
     
    } catch (error, stack) {
      debugPrint("❌ [GoogleSignIn] Token fetch error: $error");
      debugPrint(stack.toString());
      _showErrorMessage('Failed to get authentication tokens: $error');
    }
  }

  Future<void> _handleSignOut() async {
    if (_isSigningOut) return;

    setState(() => _isSigningOut = true);

    try {
      await _googleSignIn.signOut();
      if (mounted) {
        setState(() {
          _currentUser = null;
          _accessToken = null;
          _idToken = null;
        });
      }
      debugPrint("✔️ [GoogleSignIn] Signed out successfully");
      _showSuccessMessage('Successfully signed out');
    } catch (error, stack) {
      debugPrint("❌ [GoogleSignIn] Sign out error: $error");
      debugPrint(stack.toString());
      _showErrorMessage('Sign out failed: $error');
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  Future<void> _refreshAuthState() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleSignInAccount? account = await _googleSignIn.signInSilently();
      if (account != null) {
        await _getAuthTokens(account);
        _showSuccessMessage('Authentication state refreshed');
      } else {
        setState(() {
          _currentUser = null;
          _accessToken = null;
          _idToken = null;
        });
      }
    } catch (error) {
      _showErrorMessage(
          'Failed to refresh authentication state: \${error.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _sendIdTokenToBackend(String idToken) async {
    try {
      final response = await http.post(
        Uri.parse(
            "https://smart-healthcare-rho.vercel.app/api/v1/auth/google/mobile"), // 👈 change to your backend URL
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"idToken": idToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("✅ Backend Response: $data");

        _showSuccessMessage(
            "Google login successful: ${data['data']['user']['email']}");

        // store JWT accessToken if needed
        final String accessToken = data['data']['accessToken'];
        debugPrint("App AccessToken: $accessToken");
      } else {
        debugPrint("❌ Backend Error: ${response.body}");
        _showErrorMessage("Login failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Exception: $e");
      _showErrorMessage("Could not reach backend: $e");
    }
  }


  void _showSuccessMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      textColor: AppTheme.lightTheme.colorScheme.onSecondary,
    );
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.error,
      textColor: AppTheme.lightTheme.colorScheme.onError,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Google Sign In Tester',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        foregroundColor: AppTheme.lightTheme.appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refreshAuthState,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
            tooltip: 'Refresh Authentication State',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshAuthState,
          color: AppTheme.lightTheme.colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    kToolbarHeight -
                    4.h,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Authentication Status Section
                  AuthenticationStatusWidget(
                    isAuthenticated: _currentUser != null,
                    isLoading: _isLoading,
                  ),

                  SizedBox(height: 4.h),

                  // Google Sign In Button or User Info
                  if (_currentUser == null) ...[
                    GoogleSignInButtonWidget(
                      onPressed: _handleSignIn,
                      isLoading: _isLoading,
                    ),
                    SizedBox(height: 3.h),
                    Container(
                      width: 85.w,
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surfaceTint
                            .withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          CustomIconWidget(
                            iconName: 'info',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 6.w,
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Test Google Authentication',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'This app allows you to test Google Sign In functionality without Firebase integration. Sign in to view user information and authentication tokens.',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // User Information Card
                    UserInfoCardWidget(user: _currentUser!),

                    SizedBox(height: 3.h),

                    // Sign Out Button
                    SignOutButtonWidget(
                      onPressed: _handleSignOut,
                      isLoading: _isSigningOut,
                    ),

                    // Developer Information Section
                    DeveloperInfoWidget(
                      user: _currentUser,
                      accessToken: _accessToken,
                      idToken: _idToken,
                    ),
                  ],

                  SizedBox(height: 4.h),

                  // Footer Information
                  Container(
                    width: 85.w,
                    padding: EdgeInsets.all(3.w),
                    child: Column(
                      children: [
                        Text(
                          'Google Sign In Tester v1.0',
                          style: AppTheme.lightTheme.textTheme.labelMedium
                              ?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'For testing Google authentication flows',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
