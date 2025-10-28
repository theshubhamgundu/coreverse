import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/models/gamification.dart';

class GamificationScreen extends StatefulWidget {
  const GamificationScreen({super.key});

  @override
  State<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends State<GamificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initializeGamificationData();
  }

  void _initializeGamificationData() {
    // Initialize sample achievements and quests
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<UserDataProvider>(context, listen: false);
      // This would be loaded from storage in a real app
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements & Rewards'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Achievements'),
            Tab(text: 'Daily Quests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildAchievementsTab(),
          _buildQuestsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Level Card
              _buildLevelCard(provider.userLevel),
              const SizedBox(height: 20),

              // Stats Grid
              _buildStatsGrid(provider.userStats),
              const SizedBox(height: 20),

              // Recent Achievements
              const Text(
                'Recent Achievements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildRecentAchievements(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAchievementsTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final sampleAchievements = _getSampleAchievements();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Progress Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber[700]!, Colors.amber[500]!],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Achievements Unlocked',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '${provider.userStats.achievementsUnlocked} / ${sampleAchievements.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Achievement Categories
            ...AchievementCategory.values.map((category) {
              final categoryAchievements = sampleAchievements
                  .where((a) => a.category == category)
                  .toList();
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getCategoryName(category),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...categoryAchievements.map((achievement) =>
                      _buildAchievementCard(achievement)),
                  const SizedBox(height: 20),
                ],
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildQuestsTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final sampleQuests = _getSampleQuests();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Coins Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange[700]!, Colors.orange[500]!],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Coins',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '${provider.userStats.coins}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Daily Quests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...sampleQuests.map((quest) => _buildQuestCard(quest, provider)),
          ],
        );
      },
    );
  }

  Widget _buildLevelCard(UserLevel level) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[700]!, Colors.purple[500]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.stars, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.levelTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Level ${level.level}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                '${level.currentXP} XP',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${level.xpForNextLevel} XP',
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: level.progress,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            '${((level.xpForNextLevel - level.currentXP))} XP to next level',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(UserStats stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Streak', '${stats.streakDays} days', Icons.local_fire_department, Colors.orange),
        _buildStatCard('Transactions', '${stats.totalTransactions}', Icons.receipt, Colors.blue),
        _buildStatCard('Achievements', '${stats.achievementsUnlocked}', Icons.emoji_events, Colors.amber),
        _buildStatCard('Coins', '${stats.coins}', Icons.monetization_on, Colors.green),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAchievements(UserDataProvider provider) {
    final sampleAchievements = _getSampleAchievements().take(3).toList();

    return Column(
      children: sampleAchievements
          .map((achievement) => _buildAchievementCard(achievement))
          .toList(),
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: achievement.isUnlocked ? Colors.white : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: achievement.isUnlocked
              ? achievement.color.withOpacity(0.5)
              : Colors.grey[400]!,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: achievement.isUnlocked
                  ? achievement.color.withOpacity(0.2)
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              achievement.icon,
              color: achievement.isUnlocked ? achievement.color : Colors.grey,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: achievement.isUnlocked ? Colors.black : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: TextStyle(
                    color: achievement.isUnlocked ? Colors.grey[600] : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              if (achievement.isUnlocked)
                const Icon(Icons.check_circle, color: Colors.green)
              else
                const Icon(Icons.lock, color: Colors.grey),
              const SizedBox(height: 4),
              Text(
                '+${achievement.points} XP',
                style: TextStyle(
                  color: achievement.isUnlocked ? achievement.color : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestCard(DailyQuest quest, UserDataProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: quest.isCompleted ? Colors.green[50] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: quest.isCompleted ? Colors.green : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quest.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: quest.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              if (quest.isCompleted)
                const Icon(Icons.check_circle, color: Colors.green)
              else
                Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            quest.description,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: quest.progressPercentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    quest.isCompleted ? Colors.green : Colors.blue,
                  ),
                  minHeight: 8,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${quest.progress}/${quest.target}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.stars, color: Colors.amber[700], size: 16),
              const SizedBox(width: 4),
              Text(
                '+${quest.xpReward} XP',
                style: TextStyle(
                  color: Colors.amber[700],
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.monetization_on, color: Colors.orange[700], size: 16),
              const SizedBox(width: 4),
              Text(
                '+${quest.coinReward} coins',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getCategoryName(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.savings:
        return 'Savings Achievements';
      case AchievementCategory.investment:
        return 'Investment Achievements';
      case AchievementCategory.social:
        return 'Social Achievements';
      case AchievementCategory.streak:
        return 'Streak Achievements';
      case AchievementCategory.challenge:
        return 'Challenge Achievements';
    }
  }

  List<Achievement> _getSampleAchievements() {
    return [
      Achievement(
        id: '1',
        name: 'First Steps',
        description: 'Create your first savings pot',
        icon: Icons.savings,
        color: Colors.green,
        points: 50,
        isUnlocked: true,
        unlockedDate: DateTime.now(),
        category: AchievementCategory.savings,
      ),
      Achievement(
        id: '2',
        name: 'Investor',
        description: 'Make your first investment',
        icon: Icons.trending_up,
        color: Colors.blue,
        points: 100,
        isUnlocked: false,
        category: AchievementCategory.investment,
      ),
      Achievement(
        id: '3',
        name: 'Social Butterfly',
        description: 'Join your first savings group',
        icon: Icons.group,
        color: Colors.purple,
        points: 75,
        isUnlocked: false,
        category: AchievementCategory.social,
      ),
      Achievement(
        id: '4',
        name: 'Week Warrior',
        description: 'Maintain a 7-day streak',
        icon: Icons.local_fire_department,
        color: Colors.orange,
        points: 150,
        isUnlocked: false,
        category: AchievementCategory.streak,
      ),
      Achievement(
        id: '5',
        name: 'Challenge Master',
        description: 'Complete 5 savings challenges',
        icon: Icons.emoji_events,
        color: Colors.amber,
        points: 200,
        isUnlocked: false,
        category: AchievementCategory.challenge,
      ),
    ];
  }

  List<DailyQuest> _getSampleQuests() {
    return [
      DailyQuest(
        id: '1',
        title: 'Daily Login',
        description: 'Log in to the app',
        xpReward: 10,
        coinReward: 5,
        isCompleted: true,
        type: QuestType.login,
        progress: 1,
        target: 1,
      ),
      DailyQuest(
        id: '2',
        title: 'Save Money',
        description: 'Add ₹100 to any savings pot',
        xpReward: 25,
        coinReward: 10,
        isCompleted: false,
        type: QuestType.savings,
        progress: 0,
        target: 100,
      ),
      DailyQuest(
        id: '3',
        title: 'Track Spending',
        description: 'Add 3 transactions',
        xpReward: 20,
        coinReward: 8,
        isCompleted: false,
        type: QuestType.transaction,
        progress: 1,
        target: 3,
      ),
    ];
  }
}
