import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/models/firebase/insight_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';

class InsightService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  InsightService();

  CollectionReference<Map<String, dynamic>> _insightsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('insights');

  /// Streams the list of insights for a given user, ordered by updatedAt descending.
  Stream<List<InsightModel>> streamInsights(String userId) {
    return _insightsCollection(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return InsightModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }
}

final insightServiceProvider = Provider((ref) => InsightService());

/// Stream provider for the current user's insights.
final currentUserInsightsStreamProvider = StreamProvider.autoDispose<List<InsightModel>>((ref) {
  // Watch user stream to ensure auth exists
  final userAsync = ref.watch(currentUserStreamProvider);
  
  return userAsync.when(
    data: (user) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return Stream.value([]);
      return ref.watch(insightServiceProvider).streamInsights(uid);
    },
    loading: () => Stream.value([]),
    error: (err, stack) => Stream.value([]),
  );
});
