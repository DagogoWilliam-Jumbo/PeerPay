import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum TransactionType {
  expense('expense', 'Expense'),
  income('income', 'Income');

  const TransactionType(this.slug, this.label);
  final String slug;
  final String label;

  static TransactionType? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final type in TransactionType.values) {
      if (type.slug == slug) return type;
    }
    return null;
  }
}

enum TransactionCategory {
  food('food', 'Food'),
  transport('transport', 'Transport'),
  data('data', 'Data'),
  housing('housing', 'Housing'),
  social('social', 'Social'),
  groceries('groceries', 'Groceries'),
  entertainment('entertainment', 'Entertainment'),
  work('work', 'Work'),
  miscellaneous('miscellaneous', 'Miscellaneous');

  const TransactionCategory(this.slug, this.label);
  final String slug;
  final String label;

  IconData get icon {
    switch (this) {
      case TransactionCategory.food:
        return Icons.restaurant_outlined;
      case TransactionCategory.transport:
        return Icons.directions_bus_outlined;
      case TransactionCategory.data:
        return Icons.sensors_outlined;
      case TransactionCategory.housing:
        return Icons.home_outlined;
      case TransactionCategory.social:
        return Icons.people_outline_rounded;
      case TransactionCategory.groceries:
        return Icons.shopping_bag_outlined;
      case TransactionCategory.entertainment:
        return Icons.movie_outlined;
      case TransactionCategory.work:
        return Icons.work_outline_rounded;
      case TransactionCategory.miscellaneous:
        return Icons.more_horiz_outlined;
    }
  }

  static TransactionCategory? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final cat in TransactionCategory.values) {
      if (cat.slug == slug) return cat;
    }
    return null;
  }
}

class TransactionModel {
  final String id;
  final String userId;
  final String? peerGroupKey;
  final TransactionType type;
  final TransactionCategory? category;
  final int amountKobo;
  final String currency;
  final String? note;
  final DateTime transactionDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;
  final DateTime? deletedAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    this.peerGroupKey,
    required this.type,
    this.category,
    required this.amountKobo,
    this.currency = 'NGN',
    this.note,
    required this.transactionDate,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
    this.deletedAt,
  });

  /// Helper to get the amount formatted in Naira (double)
  double get amountNaira => amountKobo / 100.0;

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return TransactionModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      peerGroupKey: map['peerGroupKey'] as String?,
      type: TransactionType.fromSlug(map['type'] as String?) ?? TransactionType.expense,
      category: TransactionCategory.fromSlug(map['category'] as String?),
      amountKobo: map['amountKobo'] as int? ?? 0,
      currency: map['currency'] as String? ?? 'NGN',
      note: map['note'] as String?,
      transactionDate: parseDate(map['transactionDate']) ?? DateTime.now(),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      isDeleted: map['isDeleted'] as bool? ?? false,
      deletedAt: parseDate(map['deletedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      if (peerGroupKey != null) 'peerGroupKey': peerGroupKey,
      'type': type.slug,
      if (category != null) 'category': category!.slug,
      'amountKobo': amountKobo,
      'currency': currency,
      if (note != null && note!.isNotEmpty) 'note': note,
      'transactionDate': Timestamp.fromDate(transactionDate),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': Timestamp.fromDate(deletedAt!),
    };
  }

  TransactionModel copyWith({
    String? userId,
    String? peerGroupKey,
    TransactionType? type,
    TransactionCategory? category,
    int? amountKobo,
    String? currency,
    String? note,
    DateTime? transactionDate,
    DateTime? updatedAt,
    bool? isDeleted,
    DateTime? deletedAt,
  }) {
    return TransactionModel(
      id: id,
      userId: userId ?? this.userId,
      peerGroupKey: peerGroupKey ?? this.peerGroupKey,
      type: type ?? this.type,
      category: category ?? this.category,
      amountKobo: amountKobo ?? this.amountKobo,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      transactionDate: transactionDate ?? this.transactionDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
