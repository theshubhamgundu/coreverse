import 'package:uuid/uuid.dart';

enum GroupPrivacy {
  public,
  private,
}

class SavingsGroup {
  final String id;
  final String name;
  final String description;
  final double goalAmount;
  final double currentAmount;
  final GroupPrivacy privacy;
  final List<String> memberIds;
  final String creatorId;
  final DateTime createdAt;

  SavingsGroup({
    String? id,
    required this.name,
    required this.description,
    required this.goalAmount,
    required this.currentAmount,
    required this.privacy,
    required this.memberIds,
    required this.creatorId,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  double get progress => (currentAmount / goalAmount) * 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'goalAmount': goalAmount,
      'currentAmount': currentAmount,
      'privacy': privacy.name,
      'memberIds': memberIds,
      'creatorId': creatorId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SavingsGroup.fromJson(Map<String, dynamic> json) {
    return SavingsGroup(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      goalAmount: json['goalAmount'].toDouble(),
      currentAmount: json['currentAmount'].toDouble(),
      privacy: GroupPrivacy.values.firstWhere((e) => e.name == json['privacy']),
      memberIds: List<String>.from(json['memberIds']),
      creatorId: json['creatorId'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

enum ChallengeCategory {
  savings,
  streak,
  transactions,
  roundUp,
}

enum ChallengeDuration {
  oneWeek,
  twoWeeks,
  oneMonth,
}

class FriendChallenge {
  final String id;
  final String challengerId;
  final String opponentId;
  final ChallengeCategory category;
  final ChallengeDuration duration;
  final double? stakes;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final double challengerProgress;
  final double opponentProgress;

  FriendChallenge({
    String? id,
    required this.challengerId,
    required this.opponentId,
    required this.category,
    required this.duration,
    this.stakes,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.challengerProgress = 0.0,
    this.opponentProgress = 0.0,
  }) : id = id ?? const Uuid().v4();

  String get categoryName {
    switch (category) {
      case ChallengeCategory.savings:
        return 'Savings Challenge';
      case ChallengeCategory.streak:
        return 'Streak Challenge';
      case ChallengeCategory.transactions:
        return 'Transaction Challenge';
      case ChallengeCategory.roundUp:
        return 'Round-Up Challenge';
    }
  }

  int get daysRemaining => endDate.difference(DateTime.now()).inDays;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'challengerId': challengerId,
      'opponentId': opponentId,
      'category': category.name,
      'duration': duration.name,
      'stakes': stakes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'challengerProgress': challengerProgress,
      'opponentProgress': opponentProgress,
    };
  }

  factory FriendChallenge.fromJson(Map<String, dynamic> json) {
    return FriendChallenge(
      id: json['id'],
      challengerId: json['challengerId'],
      opponentId: json['opponentId'],
      category: ChallengeCategory.values.firstWhere((e) => e.name == json['category']),
      duration: ChallengeDuration.values.firstWhere((e) => e.name == json['duration']),
      stakes: json['stakes']?.toDouble(),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isActive: json['isActive'] ?? true,
      challengerProgress: json['challengerProgress']?.toDouble() ?? 0.0,
      opponentProgress: json['opponentProgress']?.toDouble() ?? 0.0,
    );
  }
}

class LeaderboardEntry {
  final String userId;
  final String username;
  final String? avatarUrl;
  final double amount;
  final int rank;

  LeaderboardEntry({
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.amount,
    required this.rank,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'avatarUrl': avatarUrl,
      'amount': amount,
      'rank': rank,
    };
  }

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'],
      username: json['username'],
      avatarUrl: json['avatarUrl'],
      amount: json['amount'].toDouble(),
      rank: json['rank'],
    );
  }
}
