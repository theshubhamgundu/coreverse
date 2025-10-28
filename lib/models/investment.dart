import 'package:uuid/uuid.dart';

enum AssetType {
  stocks,
  crypto,
  mutualFunds,
  bonds,
  gold,
  realEstate,
}

class Investment {
  final String id;
  final String name;
  final AssetType assetType;
  final double amount;
  final double currentValue;
  final DateTime purchaseDate;
  final int quantity;

  Investment({
    String? id,
    required this.name,
    required this.assetType,
    required this.amount,
    required this.currentValue,
    required this.purchaseDate,
    this.quantity = 1,
  }) : id = id ?? const Uuid().v4();

  double get gainLoss => currentValue - amount;
  double get gainLossPercentage => ((currentValue - amount) / amount) * 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'assetType': assetType.name,
      'amount': amount,
      'currentValue': currentValue,
      'purchaseDate': purchaseDate.toIso8601String(),
      'quantity': quantity,
    };
  }

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id'],
      name: json['name'],
      assetType: AssetType.values.firstWhere((e) => e.name == json['assetType']),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: DateTime.parse(json['purchaseDate']),
      quantity: json['quantity'] ?? 1,
    );
  }
}

class InvestmentGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime deadline;
  final String description;

  InvestmentGoal({
    String? id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    this.description = '',
  }) : id = id ?? const Uuid().v4();

  double get progress => (currentAmount / targetAmount) * 100;
  int get daysRemaining => deadline.difference(DateTime.now()).inDays;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadline': deadline.toIso8601String(),
      'description': description,
    };
  }

  factory InvestmentGoal.fromJson(Map<String, dynamic> json) {
    return InvestmentGoal(
      id: json['id'],
      name: json['name'],
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0.0,
      deadline: DateTime.parse(json['deadline']),
      description: json['description'] ?? '',
    );
  }
}
