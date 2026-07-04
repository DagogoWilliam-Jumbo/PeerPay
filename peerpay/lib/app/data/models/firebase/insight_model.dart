import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';

enum InsightType {
  aboveAverage('aboveAverage', 'Above Average'),
  withinRange('withinRange', 'Within Range'),
  efficient('efficient', 'Efficient'),
  warning('warning', 'Warning');

  const InsightType(this.slug, this.label);
  final String slug;
  final String label;

  static InsightType? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final type in InsightType.values) {
      if (type.slug == slug) return type;
    }
    return null;
  }
}

class InsightModel {
  final String id;
  final String month;
  final String title;
  final String description;
  final InsightType type;
  final TransactionCategory? category;
  final DateTime updatedAt;

  const InsightModel({
    required this.id,
    required this.month,
    required this.title,
    required this.description,
    required this.type,
    this.category,
    required this.updatedAt,
  });

  factory InsightModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    return InsightModel(
      id: id,
      month: map['month'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      type: InsightType.fromSlug(map['type'] as String?) ?? InsightType.warning,
      category: TransactionCategory.fromSlug(map['category'] as String?),
      updatedAt: parseDate(map['updatedAt'] ?? map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'month': month,
      'title': title,
      'description': description,
      'type': type.slug,
      if (category != null) 'category': category!.slug,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
