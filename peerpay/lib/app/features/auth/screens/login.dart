import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/core/widgets/custom_text_field.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/services/firebase/firebase_auth_service.dart';
import 'package:peerpay/app/theme/colors.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _authService = FirebaseAuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    await _runAuth(_authService.signInWithGoogle);
  }

  Future<void> _signInWithApple() async {
    await _runAuth(_authService.signInWithApple);
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showAuthError('Please enter your email and password.');
      return;
    }

    await _runAuth(
      () => _authService.signInUserWithEmailAndPassword(email, password),
    );
  }

  Future<void> _runAuth(
    Future<UserCredential?> Function() signIn,
  ) async {
    if (_isLoading) return;

    debugPrint('[Login] auth started');
    setState(() => _isLoading = true);
    PeerPayLoader.show(context);

    try {
      final credential = await signIn();
      debugPrint('[Login] auth finished, credential: ${credential != null}');
      if (!mounted) return;
      if (credential == null) {
        debugPrint('[Login] cancelled by user');
        return;
      }

      PeerPayLoader.hide(context);
      debugPrint('[Login] auth success — AuthService will route');
    } on FirebaseAuthException catch (e) {
      debugPrint('[Login] FirebaseAuthException: ${e.code} ${e.message}');
      if (!mounted) return;
      _showAuthError(_authErrorMessage(e));
    } catch (e, st) {
      debugPrint('[Login] unexpected error: $e\n$st');
      if (!mounted) return;
      _showAuthError('Something went wrong. Please try again.');
    } finally {
      PeerPayLoader.hide(context);
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAuthError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Inter')),
        backgroundColor: AppColors.getPrimaryText(context),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20.w),
      ),
    );
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Sign in failed. Please try again.';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Area: Branding
                Center(
                  child: Container(
                    height: 56.h,
                    width: 56.h,
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.getDivider(context),
                        width: 1,
                      ),
                    ),
                    padding: EdgeInsets.all(12.w),
                    child: Image.asset(
                      AppColors.getLogoPath(context),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  "Welcome to PeerPay",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Track spending. Compare smarter.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.sp,
                    color: AppColors.getSecondaryText(context),
                  ),
                ),

                SizedBox(height: 36.h),

                // Social Auth Row (iOS) or Single Button (Android)
                if (isIOS)
                  Row(
                    children: [
                      Expanded(
                        child: ButtonIconPath(
                          text: "Google",
                          iconPath: "assets/icons/google.svg",
                          border: true,
                          noColor: true,
                          disabled: _isLoading,
                          borderColor: AppColors.getDivider(context),
                          onTap: _signInWithGoogle,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ButtonIconPath(
                          text: "Apple",
                          iconPath: "assets/icons/apple.svg",
                          color: AppColors.getPrimaryText(context),
                          border: true,
                          noColor:
                              false, // matches active text color dynamically
                          disabled: _isLoading,
                          borderColor: AppColors.getDivider(context),
                          onTap: _signInWithApple,
                        ),
                      ),
                    ],
                  )
                else
                  ButtonIconPath(
                    text: "Continue with Google",
                    iconPath: "assets/icons/google.svg",
                    border: true,
                    noColor: true,
                    disabled: _isLoading,
                    borderColor: AppColors.getDivider(context),
                    onTap: _signInWithGoogle,
                  ),

                SizedBox(height: 24.h),

                // Subtle Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: AppColors.getDivider(context)),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        "or",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.sp,
                          color: AppColors.getSecondaryText(context),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: AppColors.getDivider(context)),
                    ),
                  ],
                ),

                SizedBox(height: 24.h),

                // Email Field
                Text(
                  "Email",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.getSecondaryText(context),
                  ),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  controller: _emailController,
                  hintText: "name@university.edu",
                  textType: TextInputType.emailAddress,
                ),

                SizedBox(height: 20.h),

                // Password Field
                Text(
                  "Password",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.getSecondaryText(context),
                  ),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  controller: _passwordController,
                  hintText: "••••••••",
                  obscureText: _obscurePassword,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.sp,
                      color: AppColors.getSecondaryText(context),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      context.go('/forgot-password');
                    },
                    child: Text(
                      "Forgot Password?",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 32.h),

                // Sign In Button
                Button(
                  text: "Sign In",
                  border: false,
                  disabled: _isLoading,
                  isLoading: _isLoading,
                  loadingText: "Signing in...",
                  onTap: _signInWithEmail,
                ),

                SizedBox(height: 24.h),

                // Don't have an account? Sign Up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don’t have an account? ",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.sp,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push('/signup');
                      },
                      child: Text(
                        "Sign Up",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getPrimaryText(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
