import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Ref _ref;

  TransactionService(this._ref);

  CollectionReference<Map<String, dynamic>> _transactionsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('transactions');

  /// Adds a new transaction, retrieving the user profile to fetch peerGroupKey.
  Future<void> addTransaction({
    required String userId,
    required TransactionType type,
    required TransactionCategory? category,
    required int amountKobo,
    String? note,
    required DateTime transactionDate,
  }) async {
    try {
      // Fetch user to get peerGroupKey
      final user = await _ref.read(userServiceProvider).getUser(userId);
      final peerGroupKey = user?.peerGroupKey;

      final docRef = _transactionsCollection(userId).doc();
      final transaction = TransactionModel(
        id: docRef.id,
        userId: userId,
        peerGroupKey: peerGroupKey,
        type: type,
        category: category,
        amountKobo: amountKobo,
        note: note,
        transactionDate: transactionDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set({
        ...transaction.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error adding transaction: $e');
      }
      rethrow;
    }
  }

  /// Updates an existing transaction.
  Future<void> updateTransaction({
    required String userId,
    required String transactionId,
    required TransactionType type,
    required TransactionCategory? category,
    required int amountKobo,
    String? note,
    required DateTime transactionDate,
  }) async {
    try {
      final docRef = _transactionsCollection(userId).doc(transactionId);
      await docRef.update({
        'type': type.slug,
        'category': category?.slug,
        'amountKobo': amountKobo,
        'note': note,
        'transactionDate': Timestamp.fromDate(transactionDate),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating transaction: $e');
      }
      rethrow;
    }
  }

  /// Soft deletes a transaction by setting `isDeleted = true`.
  Future<void> softDeleteTransaction({
    required String userId,
    required String transactionId,
  }) async {
    try {
      final docRef = _transactionsCollection(userId).doc(transactionId);
      await docRef.update({
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error soft deleting transaction: $e');
      }
      rethrow;
    }
  }

  /// Stream of non-deleted transactions for a user sorted by transactionDate.
  Stream<List<TransactionModel>> streamTransactions(String userId) {
    return _transactionsCollection(userId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('transactionDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TransactionModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }
}

final transactionServiceProvider = Provider((ref) => TransactionService(ref));

final userTransactionsStreamProvider = StreamProvider.autoDispose<List<TransactionModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  return ref.watch(transactionServiceProvider).streamTransactions(uid);
});
