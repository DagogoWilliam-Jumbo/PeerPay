import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _users.doc(uid);

  /// Creates a minimal user document after sign-up if one does not exist.
  Future<void> ensureUserDocument({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    try {
      final docRef = _userDoc(uid);
      final snap = await docRef.get();
      if (snap.exists) return;

      final user = UserModel.minimal(
        id: uid,
        email: email,
        displayName: displayName,
      );

      await docRef.set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error ensuring user document: $e');
      }
      rethrow;
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final snap = await _userDoc(uid).get();
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromMap(snap.data()!, snap.id);
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user: $e');
      }
      rethrow;
    }
  }

  Stream<UserModel?> streamUser(String uid) {
    return _userDoc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!, doc.id);
    });
  }

  Future<void> completeProfileSetup({
    required String uid,
    required YearOfStudy yearOfStudy,
    required Faculty faculty,
    required IncomeRange incomeRange,
    String? displayName,
  }) async {
    try {
      final peerGroupKey = UserModel.buildPeerGroupKey(
        yearOfStudy: yearOfStudy,
        faculty: faculty,
        incomeRange: incomeRange,
      );

      final updates = <String, dynamic>{
        'yearOfStudy': yearOfStudy.slug,
        'faculty': faculty.slug,
        'incomeRange': incomeRange.slug,
        'peerGroupKey': peerGroupKey,
        'profileSetupComplete': true,
        'university': kDefaultUniversity,
        'universitySlug': kDefaultUniversitySlug,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final trimmedName = displayName?.trim();
      if (trimmedName != null && trimmedName.isNotEmpty) {
        updates['displayName'] = trimmedName;
      }

      await _userDoc(uid).update(updates);
    } catch (e) {
      if (kDebugMode) {
        print('Error completing profile setup: $e');
      }
      rethrow;
    }
  }

  /// Updates the user's theme preference.
  Future<void> updateThemePreference({
    required String uid,
    required String themePreference,
  }) async {
    try {
      await _userDoc(uid).update({
        'themePreference': themePreference,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating theme preference: $e');
      }
      rethrow;
    }
  }

  /// Updates the user's avatar path.
  Future<void> updateAvatarPath({
    required String uid,
    required String avatarPath,
  }) async {
    try {
      await _userDoc(uid).update({
        'avatarPath': avatarPath,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating avatar path: $e');
      }
      rethrow;
    }
  }
}

final userServiceProvider = Provider((ref) => UserService());

final currentUserStreamProvider = StreamProvider.autoDispose<UserModel?>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(userServiceProvider).streamUser(uid);
});

final userFutureProvider = FutureProvider.autoDispose
    .family<UserModel?, String>((ref, uid) {
  return ref.watch(userServiceProvider).getUser(uid);
});
