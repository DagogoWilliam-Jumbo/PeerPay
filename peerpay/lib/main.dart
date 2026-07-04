import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/navigation/root_navigator.dart';
import 'package:peerpay/app/data/services/auth_service.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/theme/theme.dart';
import 'package:peerpay/firebase_options.dart';

Future<void> setOrientation() async {
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}

void setSystemUIOverlayStyle() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
}

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> initializeCrashlytics() async {
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack);
    return true;
  };
}

// Future<void> initializeOneSignal() async {
//   // Remove this method to stop OneSignal debug logs
//   OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
//   OneSignal.initialize("456bf6b6-a958-4a1b-a734-492ccbc0eb71");
//   // The prompt for push notifications will be handled in the auth flow
// }

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await setOrientation();
    setSystemUIOverlayStyle();
    await initializeFirebase();
    await initializeCrashlytics();
    // await initializeOneSignal();
    // await RevenueCatService.initialize();
  } catch (e) {
    debugPrint(e.toString());
  } finally {
    FlutterNativeSplash.remove();
  }
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);
    final themePref = userAsync.asData?.value?.themePreference ?? 'system';

    ThemeMode themeMode;
    if (themePref == 'light') {
      themeMode = ThemeMode.light;
    } else if (themePref == 'dark') {
      themeMode = ThemeMode.dark;
    } else {
      themeMode = ThemeMode.system;
    }

    return ScreenUtilInit(
      designSize: const Size(402, 874), // Adapted standard responsive design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'PeerPay',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: const AuthService(),
      ),
    );
  }
}
