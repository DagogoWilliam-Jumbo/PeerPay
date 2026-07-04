import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';

class PeerBenchmarkModel {
  final String peerGroupKey;
  final int sampleSize;
  final bool eligibleForBenchmarking;
  final DateTime updatedAt;
  
  /// Type-safe map of category averages in minor units (Kobo)
  final Map<TransactionCategory, int> categoryAveragesKobo;

  const PeerBenchmarkModel({
    required this.peerGroupKey,
    required this.sampleSize,
    required this.eligibleForBenchmarking,
    required this.updatedAt,
    required this.categoryAveragesKobo,
  });

  /// Helper to get the average in Naira for a specific category
  double getAverageNairaFor(TransactionCategory category) {
    final kobo = categoryAveragesKobo[category] ?? 0;
    return kobo / 100.0;
  }

  factory PeerBenchmarkModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    final rawAverages = map['categoryAveragesKobo'] as Map<String, dynamic>? ?? {};
    final Map<TransactionCategory, int> parsedAverages = {};

    for (final key in rawAverages.keys) {
      final category = TransactionCategory.fromSlug(key);
      if (category != null) {
        // Handle double or int safely from Firestore payload
        final numValue = rawAverages[key];
        if (numValue is num) {
          parsedAverages[category] = numValue.round();
        }
      }
    }

    return PeerBenchmarkModel(
      peerGroupKey: docId,
      sampleSize: map['sampleSize'] as int? ?? 0,
      eligibleForBenchmarking: map['eligibleForBenchmarking'] as bool? ?? false,
      updatedAt: parseDate(map['updatedAt']) ?? DateTime.now(),
      categoryAveragesKobo: parsedAverages,
    );
  }

  Map<String, dynamic> toMap() {
    final Map<String, int> rawAverages = {};
    categoryAveragesKobo.forEach((category, value) {
      rawAverages[category.slug] = value;
    });

    return {
      'sampleSize': sampleSize,
      'eligibleForBenchmarking': eligibleForBenchmarking,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'categoryAveragesKobo': rawAverages,
    };
  }
}
