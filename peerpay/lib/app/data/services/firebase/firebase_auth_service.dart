// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:cloud_functions/cloud_functions.dart';

class FirebaseAuthService {
  // Future<void> loginOneSignal(String userId) async {
  //   OneSignal.login(userId);
  // }

  // Future<void> requestOneSignalPermission() async {
  //   await OneSignal.Notifications.requestPermission(true);
  // }

  // Future<void> logoutOneSignal() async {
  //   OneSignal.logout();
  // }

  Future<UserCredential> signInAnonymously() async {
    final UserCredential userCredential = await FirebaseAuth.instance
        .signInAnonymously();
    return userCredential;
  }

  Future<UserCredential> registerUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      User user = userCredential.user!;
      user.sendEmailVerification();
      return userCredential;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<UserCredential> signInUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final user = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return user;
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No user signed in',
      );
    }

    // Call backend to delete user data first
    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('deleteUserAccountAndData')
          .call({'userId': user.uid});

      final success = result.data['success'] as bool? ?? false;
      if (!success) {
        final errors = result.data['errors'] as List? ?? [];
        throw FirebaseAuthException(
          code: 'backend-deletion-failed',
          message:
              'Backend cleanup failed: ${errors.isNotEmpty ? errors.join(", ") : "Unknown error"}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error calling deleteUserAccountAndData: $e");
      }
      rethrow;
    }

    // If backend deletion is successful, the Auth user is already deleted by the backend.
    // The client just needs to proceed with local logout/cleanup.
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;

      // Initialize if not already initialized
      await googleSignIn.initialize();

      // Authenticate user - returns Future<GoogleSignInAccount>
      final GoogleSignInAccount gUser = await googleSignIn.authenticate();

      // Get authentication tokens
      final GoogleSignInAuthentication gAuth = gUser.authentication;

      // Create credentials for Firebase Auth
      // Note: In google_sign_in 7.x, GoogleSignInAuthentication only has idToken
      // Firebase Auth works with just idToken for Google Sign In
      final credential = GoogleAuthProvider.credential(
        idToken: gAuth.idToken,
        // accessToken is optional - Firebase Auth can work with just idToken
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      // Handle Google Sign In specific errors (e.g., user cancellation)
      if (kDebugMode) {
        print('Google Sign In Error: ${e.code} - ${e.description}');
      }
      // Return null if user cancelled, rethrow other errors
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Firebase Auth Error: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error during Google Sign In: $e');
      }
      rethrow;
    }
  }

  // Apple login method
  Future<UserCredential?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ], // later collect their names
      );

      final oAuthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      return await FirebaseAuth.instance.signInWithCredential(oAuthCredential);
    } on SignInWithAppleAuthorizationException catch (e) {
      // User cancelled or there was an authorization error
      if (kDebugMode) {
        print("Apple Sign In Authorization Error: ${e.code} - ${e.message}");
      }

      // Only return null for user cancellation
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }

      // Rethrow other authorization errors
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        print("Error during Sign in with Apple: $e");
        print("Error type: ${e.runtimeType}");
      }
      rethrow; // Rethrow instead of returning null silently
    }
  }

  Future resetPassword(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<void> reauthenticateWithPassword(String password) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No user signed in',
      );
    }

    AuthCredential credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  Future<void> verifyBeforeUpdateEmail(String newEmail) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No user signed in',
      );
    }
    await user.verifyBeforeUpdateEmail(newEmail);
  }
}
