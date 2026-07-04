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

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _authService = FirebaseAuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _signUpWithGoogle() async {
    await _runAuth(_authService.signInWithGoogle);
  }

  Future<void> _signUpWithApple() async {
    await _runAuth(_authService.signInWithApple);
  }

  Future<void> _signUpWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showAuthError('Please enter your email and password.');
      return;
    }

    if (password.length < 6) {
      _showAuthError('Password must be at least 6 characters.');
      return;
    }

    await _runAuth(
      () => _authService.registerUserWithEmailAndPassword(email, password),
    );
  }

  Future<void> _runAuth(
    Future<UserCredential?> Function() signUp,
  ) async {
    if (_isLoading) return;

    debugPrint('[SignUp] auth started');
    setState(() => _isLoading = true);
    PeerPayLoader.show(context);

    try {
      final credential = await signUp();
      debugPrint('[SignUp] auth finished, credential: ${credential != null}');
      if (!mounted) return;
      if (credential == null) {
        debugPrint('[SignUp] cancelled by user');
        return;
      }

      // Dismiss before AuthService swaps sign-up for profile setup (widget unmounts).
      PeerPayLoader.hide(context);
      debugPrint('[SignUp] auth success — AuthService will route');
    } on FirebaseAuthException catch (e) {
      debugPrint('[SignUp] FirebaseAuthException: ${e.code} ${e.message}');
      if (!mounted) return;
      _showAuthError(_authErrorMessage(e));
    } catch (e, st) {
      debugPrint('[SignUp] unexpected error: $e\n$st');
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
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email sign up is not enabled for this app.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Sign up failed. Please try again.';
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: AppColors.getPrimaryText(context)),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    onPressed: () => context.pop(),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  "Create your account",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Start tracking your spending and compare with students like you.",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.sp,
                    height: 1.4,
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
                          onTap: _signUpWithGoogle,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ButtonIconPath(
                          text: "Apple",
                          iconPath: "assets/icons/apple.svg",
                          border: true,
                          noColor: false, // matches active text color dynamically
                          disabled: _isLoading,
                          borderColor: AppColors.getDivider(context),
                          onTap: _signUpWithApple,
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
                    onTap: _signUpWithGoogle,
                  ),

                SizedBox(height: 24.h),

                // Subtle Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.getDivider(context))),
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
                    Expanded(child: Divider(color: AppColors.getDivider(context))),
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
                  hintText: "you@example.com",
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
                  hintText: "Enter password",
                  obscureText: _obscurePassword,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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

                SizedBox(height: 32.h),

                // Create Account Button
                Button(
                  text: "Create Account",
                  border: false,
                  disabled: _isLoading,
                  isLoading: _isLoading,
                  loadingText: "Creating account...",
                  onTap: _signUpWithEmail,
                ),

                SizedBox(height: 32.h),

                // Already have an account? Sign In
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.sp,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.go('/login');
                      },
                      child: Text(
                        "Sign In",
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
