import 'package:go_router/go_router.dart';
import 'package:peerpay/app/features/onboarding/first_screen_onboarding.dart';
import 'package:peerpay/app/features/onboarding/second_screen_onboarding.dart';
import 'package:peerpay/app/features/onboarding/third_screen_onboarding.dart';
import 'package:peerpay/app/features/auth/screens/login.dart';
import 'package:peerpay/app/features/auth/screens/sign_up.dart';
import 'package:peerpay/app/features/auth/screens/forgot_password.dart';

/// Routes available while signed out (onboarding + auth screens).
final GoRouter publicRouter = GoRouter(
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const FirstScreenOnboarding(),
    ),
    GoRoute(
      path: '/onboarding1',
      builder: (context, state) => const FirstScreenOnboarding(),
    ),

    GoRoute(
      path: '/onboarding2',
      builder: (context, state) => const SecondScreenOnboarding(),
    ),

    GoRoute(
      path: '/onboarding3',
      builder: (context, state) => const ThirdScreenOnboarding(),
    ),

    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignUpScreen(),
    ),

    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

  ],
);

/// Legacy export; app shell is driven by [AuthService], not this router.
@Deprecated('Use publicRouter. Authenticated routes are handled by AuthService.')
final GoRouter router = publicRouter;
