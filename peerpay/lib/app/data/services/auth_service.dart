import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/widgets/bottom_bar.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/features/auth/screens/profile_setup.dart';
import 'package:peerpay/app/routes/app_router.dart';
import 'package:peerpay/app/theme/colors.dart';

/// Root auth gate: listens to Firebase Auth and routes to the correct shell.
class AuthService extends ConsumerWidget {
  const AuthService({super.key});

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _AuthLoadingView();
        }

        if (authSnapshot.hasError) {
          return const _AuthErrorView();
        }

        final firebaseUser = authSnapshot.data;

        if (firebaseUser == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            FocusManager.instance.primaryFocus?.unfocus();
          });
          return Router.withConfig(config: publicRouter);
        }

        if (kDebugMode) {
          print('AuthService: signed in ${firebaseUser.uid}');
        }

        return _AuthenticatedFlow(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          displayName: firebaseUser.displayName,
        );
      },
    );
  }
}

/// Ensures Firestore user doc exists after sign-in; [AuthService] handles UI.
Future<void> syncUserAfterAuth(WidgetRef ref) async {
  final firebaseUser = FirebaseAuth.instance.currentUser;
  if (firebaseUser == null) return;

  await ref.read(userServiceProvider).ensureUserDocument(
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? '',
    displayName: firebaseUser.displayName,
  );
}

class _AuthenticatedFlow extends ConsumerStatefulWidget {
  const _AuthenticatedFlow({
    required this.uid,
    required this.email,
    this.displayName,
  });

  final String uid;
  final String email;
  final String? displayName;

  @override
  ConsumerState<_AuthenticatedFlow> createState() => _AuthenticatedFlowState();
}

class _AuthenticatedFlowState extends ConsumerState<_AuthenticatedFlow> {
  late Future<void> _ensureDocFuture;

  Future<void> _createEnsureFuture() {
    return ref.read(userServiceProvider).ensureUserDocument(
      uid: widget.uid,
      email: widget.email,
      displayName: widget.displayName,
    );
  }

  @override
  void initState() {
    super.initState();
    // Clear any auth-screen overlay left before this route replaced sign-up/login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PeerPayLoader.hide();
    });
    _ensureDocFuture = _createEnsureFuture();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ensureDocFuture,
      builder: (context, ensureSnapshot) {
        if (ensureSnapshot.hasError) {
          return _AuthErrorView(
            message: 'Could not load your account.',
            onRetry: () {
              setState(() {
                _ensureDocFuture = _createEnsureFuture();
              });
            },
          );
        }

        return StreamBuilder<UserModel?>(
          stream: ref.read(userServiceProvider).streamUser(widget.uid),
          builder: (context, userSnapshot) {
            final waitingForUser = userSnapshot.connectionState ==
                    ConnectionState.waiting &&
                !userSnapshot.hasData;
            final waitingForEnsure =
                ensureSnapshot.connectionState == ConnectionState.waiting;

            if (waitingForEnsure || waitingForUser) {
              return const _AuthLoadingView();
            }

            if (userSnapshot.hasError) {
              return const _AuthErrorView(
                message: 'Could not load your profile.',
              );
            }

            final user = userSnapshot.data;

            if (user == null || !user.profileSetupComplete) {
              return const ProfileSetupScreen();
            }

            return const BottomBar();
          },
        );
      },
    );
  }
}

class _AuthLoadingView extends StatelessWidget {
  const _AuthLoadingView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PeerPayLoader(height: 50, barWidth: 8),
            if (message != null) ...[
              SizedBox(height: 24.h),
              Text(
                message!,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.sp,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AuthErrorView extends StatelessWidget {
  const _AuthErrorView({this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.sp,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              if (onRetry != null) ...[
                SizedBox(height: 24.h),
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    'Try again',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getPrimaryText(context),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
