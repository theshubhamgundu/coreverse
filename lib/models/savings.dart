import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum PotIcon {
  piggyBank,
  home,
  car,
  vacation,
  education,
  emergency,
  gift,
  shopping,
}

class SavingsPot {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final PotIcon icon;
  final Color color;
  final DateTime createdAt;

  SavingsPot({
    String? id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.icon,
    required this.color,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  double get progress => (currentAmount / targetAmount) * 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'icon': icon.name,
      'color': color.value,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SavingsPot.fromJson(Map<String, dynamic> json) {
    return SavingsPot(
      id: json['id'],
      name: json['name'],
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0.0,
      icon: PotIcon.values.firstWhere((e) => e.name == json['icon']),
      color: Color(json['color']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

enum ChallengeType {
  fiftyTwoWeek,
  noSpendWeek,
  dailyTen,
}

class SavingsChallenge {
  final String id;
  final ChallengeType type;
  final double targetAmount;
  final double currentAmount;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  SavingsChallenge({
    String? id,
    required this.type,
    required this.targetAmount,
    required this.currentAmount,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  }) : id = id ?? const Uuid().v4();

  double get progress => (currentAmount / targetAmount) * 100;
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;

  String get title {
    switch (type) {
      case ChallengeType.fiftyTwoWeek:
        return '52-Week Challenge';
      case ChallengeType.noSpendWeek:
        return 'No-Spend Week';
      case ChallengeType.dailyTen:
        return 'Daily ₹10 Challenge';
    }
  }

  String get description {
    switch (type) {
      case ChallengeType.fiftyTwoWeek:
        return 'Save ₹1 in week 1, ₹2 in week 2... ₹52 in week 52';
      case ChallengeType.noSpendWeek:
        return 'No unnecessary spending for 7 days';
      case ChallengeType.dailyTen:
        return 'Save ₹10 every day for a year';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory SavingsChallenge.fromJson(Map<String, dynamic> json) {
    return SavingsChallenge(
      id: json['id'],
      type: ChallengeType.values.firstWhere((e) => e.name == json['type']),
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0.0,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isActive: json['isActive'] ?? true,
    );
  }
}

class RoundUpSettings {
  final bool isEnabled;
  final double totalRoundedUp;
  final int transactionCount;

  RoundUpSettings({
    this.isEnabled = false,
    this.totalRoundedUp = 0.0,
    this.transactionCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'isEnabled': isEnabled,
      'totalRoundedUp': totalRoundedUp,
      'transactionCount': transactionCount,
    };
  }

  factory RoundUpSettings.fromJson(Map<String, dynamic> json) {
    return RoundUpSettings(
      isEnabled: json['isEnabled'] ?? false,
      totalRoundedUp: json['totalRoundedUp']?.toDouble() ?? 0.0,
      transactionCount: json['transactionCount'] ?? 0,
    );
  }
}
