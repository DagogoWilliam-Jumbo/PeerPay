import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/models/firebase/peer_benchmark_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';

class BenchmarkService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  BenchmarkService();

  DocumentReference<Map<String, dynamic>> _benchmarkDoc(String peerGroupKey) {
    final now = DateTime.now();
    final monthKey = '${now.year}_${now.month.toString().padLeft(2, '0')}';
    return _firestore.collection('peerBenchmarks').doc('${peerGroupKey}_$monthKey');
  }

  /// Streams the peer benchmark data for a given peer group key.
  Stream<PeerBenchmarkModel?> streamBenchmark(String peerGroupKey) {
    return _benchmarkDoc(peerGroupKey).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return PeerBenchmarkModel.fromMap(snapshot.data()!, snapshot.id);
    });
  }
}

final benchmarkServiceProvider = Provider((ref) => BenchmarkService());

/// Stream provider for the current user's peer benchmark.
final currentUserBenchmarkStreamProvider = StreamProvider.autoDispose<PeerBenchmarkModel?>((ref) {
  // Watch the user's profile stream to get their current peerGroupKey
  final userAsync = ref.watch(currentUserStreamProvider);
  
  return userAsync.when(
    data: (user) {
      final cohortKey = user?.peerGroupKey;
      if (cohortKey == null) return Stream.value(null);
      return ref.watch(benchmarkServiceProvider).streamBenchmark(cohortKey);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});
