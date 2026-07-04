import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/models/firebase/insight_model.dart';
import 'package:peerpay/app/data/models/firebase/peer_benchmark_model.dart';

class TestDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> generateTestData() async {
    final user = _auth.currentUser;
    if (user == null) {
      if (kDebugMode) print('No user logged in to generate test data for.');
      return;
    }
    final uid = user.uid;

    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) return;
      final userData = UserModel.fromMap(userDoc.data()!, uid);
      final peerGroupKey = userData.peerGroupKey ?? 'test_group_key';
      
      // 1. Clear Existing Data
      final transactionCollection = _firestore.collection('users').doc(uid).collection('transactions');
      final existingTxs = await transactionCollection.get();
      for (var doc in existingTxs.docs) {
        await doc.reference.delete();
      }

      final insightsCollection = _firestore.collection('users').doc(uid).collection('insights');
      final existingInsights = await insightsCollection.get();
      for (var doc in existingInsights.docs) {
        await doc.reference.delete();
      }

      // 2. Generate Transactions
      final now = DateTime.now();
      
      final testTransactions = [
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          amountKobo: 450000, // 4500 NGN
          transactionDate: now.subtract(const Duration(hours: 2)),
          note: 'Lunch at cafeteria',
        ),
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.expense,
          category: TransactionCategory.transport,
          amountKobo: 120000, // 1200 NGN
          transactionDate: now.subtract(const Duration(hours: 5)),
          note: 'Uber to campus',
        ),
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.income,
          amountKobo: 3500000, // 35000 NGN
          transactionDate: now.subtract(const Duration(hours: 8)),
          note: 'Monthly allowance',
        ),
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.expense,
          category: TransactionCategory.data,
          amountKobo: 300000, // 3000 NGN
          transactionDate: now.subtract(const Duration(hours: 12)),
          note: 'Data subscription',
        ),
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.expense,
          category: TransactionCategory.entertainment,
          amountKobo: 750000, // 7500 NGN
          transactionDate: now.subtract(const Duration(hours: 16)),
          note: 'Movie ticket',
        ),
        TransactionModel(
          id: transactionCollection.doc().id,
          userId: uid,
          peerGroupKey: peerGroupKey,
          type: TransactionType.expense,
          category: TransactionCategory.groceries,
          amountKobo: 1200000, // 12000 NGN
          transactionDate: now.subtract(const Duration(hours: 22)),
          note: 'Weekly groceries',
        ),
      ];

      for (var tx in testTransactions) {
        await transactionCollection.doc(tx.id).set({
          ...tx.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // 2. Generate Insights
      final currentMonthStr = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      
      final testInsights = [
        InsightModel(
          id: insightsCollection.doc().id,
          month: currentMonthStr,
          title: 'High Food Expenses',
          description: 'You spent 25% more on food this month compared to your peers.',
          type: InsightType.warning,
          category: TransactionCategory.food,
          updatedAt: DateTime.now(),
        ),
        InsightModel(
          id: insightsCollection.doc().id,
          month: currentMonthStr,
          title: 'Great Savings!',
          description: 'Your transport expenses are well within range for your peer group.',
          type: InsightType.efficient,
          category: TransactionCategory.transport,
          updatedAt: DateTime.now(),
        ),
        InsightModel(
          id: insightsCollection.doc().id,
          month: currentMonthStr,
          title: 'Data Usage Alert',
          description: 'You are approaching your typical monthly average for data.',
          type: InsightType.withinRange,
          category: TransactionCategory.data,
          updatedAt: DateTime.now(),
        ),
      ];

      for (var insight in testInsights) {
        await insightsCollection.doc(insight.id).set(insight.toMap());
      }

      // 3. Generate Peer Benchmarks
      final benchmarksCollection = _firestore.collection('peerBenchmarks');
      final monthKey = '${now.year}_${now.month.toString().padLeft(2, '0')}';
      final benchmarkDocId = '${peerGroupKey}_$monthKey';
      
      final benchmark = PeerBenchmarkModel(
        peerGroupKey: peerGroupKey,
        sampleSize: 245,
        eligibleForBenchmarking: true,
        updatedAt: DateTime.now(),
        categoryAveragesKobo: {
          TransactionCategory.food: 1500000, // 15000 NGN
          TransactionCategory.transport: 650000, // 6500 NGN
          TransactionCategory.data: 400000, // 4000 NGN
          TransactionCategory.housing: 4500000, // 45000 NGN
          TransactionCategory.entertainment: 2000000, // 20000 NGN
          TransactionCategory.groceries: 2500000, // 25000 NGN
        },
      );

      await benchmarksCollection.doc(benchmarkDocId).set(benchmark.toMap());

      if (kDebugMode) print('Test data generated successfully!');
    } catch (e) {
      if (kDebugMode) print('Error generating test data: $e');
    }
  }
}
