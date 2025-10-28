import 'package:flutter/material.dart';

// Achievement model
class Achievement {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int points;
  final bool isUnlocked;
  final DateTime? unlockedDate;
  final AchievementCategory category;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.points,
    required this.isUnlocked,
    this.unlockedDate,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'points': points,
        'isUnlocked': isUnlocked,
        'unlockedDate': unlockedDate?.toIso8601String(),
        'category': category.toString(),
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        icon: Icons.emoji_events,
        color: Colors.amber,
        points: json['points'],
        isUnlocked: json['isUnlocked'],
        unlockedDate: json['unlockedDate'] != null
            ? DateTime.parse(json['unlockedDate'])
            : null,
        category: AchievementCategory.values.firstWhere(
          (e) => e.toString() == json['category'],
        ),
      );
}

enum AchievementCategory { savings, investment, social, streak, challenge }

// User level model
class UserLevel {
  final int level;
  final int currentXP;
  final int xpForNextLevel;
  final String title;

  UserLevel({
    required this.level,
    required this.currentXP,
    required this.xpForNextLevel,
    required this.title,
  });

  double get progress => currentXP / xpForNextLevel;

  String get levelTitle {
    if (level >= 50) return 'Master Saver';
    if (level >= 40) return 'Expert Investor';
    if (level >= 30) return 'Financial Guru';
    if (level >= 20) return 'Smart Saver';
    if (level >= 10) return 'Rising Star';
    return 'Beginner';
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'currentXP': currentXP,
        'xpForNextLevel': xpForNextLevel,
        'title': title,
      };

  factory UserLevel.fromJson(Map<String, dynamic> json) => UserLevel(
        level: json['level'],
        currentXP: json['currentXP'],
        xpForNextLevel: json['xpForNextLevel'],
        title: json['title'],
      );
}

// Daily quest model
class DailyQuest {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final int coinReward;
  final bool isCompleted;
  final QuestType type;
  final int progress;
  final int target;

  DailyQuest({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.coinReward,
    required this.isCompleted,
    required this.type,
    required this.progress,
    required this.target,
  });

  double get progressPercentage => (progress / target * 100).clamp(0, 100);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'xpReward': xpReward,
        'coinReward': coinReward,
        'isCompleted': isCompleted,
        'type': type.toString(),
        'progress': progress,
        'target': target,
      };

  factory DailyQuest.fromJson(Map<String, dynamic> json) => DailyQuest(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        xpReward: json['xpReward'],
        coinReward: json['coinReward'],
        isCompleted: json['isCompleted'],
        type: QuestType.values.firstWhere(
          (e) => e.toString() == json['type'],
        ),
        progress: json['progress'],
        target: json['target'],
      );
}

enum QuestType { savings, investment, social, transaction, login }

// Reward model
class Reward {
  final String id;
  final String name;
  final String description;
  final int cost;
  final IconData icon;
  final Color color;
  final RewardType type;

  Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.icon,
    required this.color,
    required this.type,
  });
}

enum RewardType { badge, theme, feature, discount }

// User stats model
class UserStats {
  final int totalSavings;
  final int totalInvestments;
  final int streakDays;
  final int totalTransactions;
  final int achievementsUnlocked;
  final int coins;

  UserStats({
    required this.totalSavings,
    required this.totalInvestments,
    required this.streakDays,
    required this.totalTransactions,
    required this.achievementsUnlocked,
    required this.coins,
  });

  Map<String, dynamic> toJson() => {
        'totalSavings': totalSavings,
        'totalInvestments': totalInvestments,
        'streakDays': streakDays,
        'totalTransactions': totalTransactions,
        'achievementsUnlocked': achievementsUnlocked,
        'coins': coins,
      };

  factory UserStats.fromJson(Map<String, dynamic> json) => UserStats(
        totalSavings: json['totalSavings'],
        totalInvestments: json['totalInvestments'],
        streakDays: json['streakDays'],
        totalTransactions: json['totalTransactions'],
        achievementsUnlocked: json['achievementsUnlocked'],
        coins: json['coins'],
      );
}
