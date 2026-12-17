import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'category_model.dart';

class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.title,
    required super.amount,
    required super.date,
    required super.category,
    super.note,
    super.receiptUrl,
    super.isIncome = false,
    required super.userId,
    super.paymentMethod = 'Bank Transfer',
    super.accountType = 'Bank Account',
    super.accountSubType = 'HDFC Bank',
    super.payerOrVendor,
    super.tags = const [],
  });

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }

  factory ExpenseModel.fromJson(Map<String, dynamic> jsonInput) {
    final json = Map<String, dynamic>.from(jsonInput);
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : const <String>[];

    return ExpenseModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: _parseDate(json['date']),
      category: json['category'] is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(json['category'] as Map))
          : CategoryModel.fromEntity(CategoryEntity.defaultCategories.first),
      note: json['note'] as String?,
      receiptUrl: json['receiptUrl'] as String?,
      isIncome: json['isIncome'] as bool? ?? false,
      userId: json['userId'] as String? ?? 'local_user',
      paymentMethod: json['paymentMethod'] as String? ?? 'Bank Transfer',
      accountType: json['accountType'] as String? ?? 'Bank Account',
      accountSubType: json['accountSubType'] as String? ?? 'HDFC Bank',
      payerOrVendor: json['payerOrVendor'] as String?,
      tags: parsedTags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': CategoryModel.fromEntity(category).toJson(),
      'note': note,
      'receiptUrl': receiptUrl,
      'isIncome': isIncome,
      'userId': userId,
      'paymentMethod': paymentMethod,
      'accountType': accountType,
      'accountSubType': accountSubType,
      'payerOrVendor': payerOrVendor,
      'tags': tags,
    };
  }

  factory ExpenseModel.fromEntity(ExpenseEntity entity) {
    return ExpenseModel(
      id: entity.id,
      title: entity.title,
      amount: entity.amount,
      date: entity.date,
      category: entity.category,
      note: entity.note,
      receiptUrl: entity.receiptUrl,
      isIncome: entity.isIncome,
      userId: entity.userId,
      paymentMethod: entity.paymentMethod,
      accountType: entity.accountType,
      accountSubType: entity.accountSubType,
      payerOrVendor: entity.payerOrVendor,
      tags: entity.tags,
    );
  }
}
