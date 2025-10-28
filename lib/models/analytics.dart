import 'package:flutter/material.dart';

// Transaction model for spending analysis
class Transaction {
  final String id;
  final String category;
  final double amount;
  final DateTime date;
  final String description;
  final TransactionType type;

  Transaction({
    required this.id,
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'description': description,
        'type': type.toString(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        category: json['category'],
        amount: json['amount'],
        date: DateTime.parse(json['date']),
        description: json['description'],
        type: TransactionType.values.firstWhere(
          (e) => e.toString() == json['type'],
        ),
      );
}

enum TransactionType { income, expense, savings, investment }

// Spending category model
class SpendingCategory {
  final String name;
  final double amount;
  final double percentage;
  final Color color;
  final IconData icon;

  SpendingCategory({
    required this.name,
    required this.amount,
    required this.percentage,
    required this.color,
    required this.icon,
  });
}

// Financial health score model
class FinancialHealthScore {
  final double score; // 0-100
  final String rating; // Excellent, Good, Fair, Poor
  final Map<String, double> factors;
  final List<String> recommendations;

  FinancialHealthScore({
    required this.score,
    required this.rating,
    required this.factors,
    required this.recommendations,
  });

  Color get scoreColor {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    if (score >= 40) return Colors.amber;
    return Colors.red;
  }
}

// Savings trend data
class SavingsTrend {
  final DateTime date;
  final double amount;

  SavingsTrend({
    required this.date,
    required this.amount,
  });
}

// Budget model
class Budget {
  final String id;
  final String category;
  final double limit;
  final double spent;
  final DateTime startDate;
  final DateTime endDate;

  Budget({
    required this.id,
    required this.category,
    required this.limit,
    required this.spent,
    required this.startDate,
    required this.endDate,
  });

  double get remaining => limit - spent;
  double get percentage => (spent / limit * 100).clamp(0, 100);
  bool get isOverBudget => spent > limit;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'limit': limit,
        'spent': spent,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'],
        category: json['category'],
        limit: json['limit'],
        spent: json['spent'],
        startDate: DateTime.parse(json['startDate']),
        endDate: DateTime.parse(json['endDate']),
      );
}
