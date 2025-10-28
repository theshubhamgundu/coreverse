import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/screens/savings/add_pot_screen.dart';
import 'package:saveup_flutter/widgets/savings_pot_card.dart';
import 'package:saveup_flutter/widgets/challenge_card.dart';
import 'package:saveup_flutter/models/savings.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Savings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pots'),
              Tab(text: 'Challenges'),
              Tab(text: 'Round-Up'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PotsTab(),
            ChallengesTab(),
            RoundUpTab(),
          ],
        ),
      ),
    );
  }
}

class PotsTab extends StatelessWidget {
  const PotsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final pots = provider.savingsPots;
        final totalSavings = provider.totalSavings;
        final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[600]!, Colors.green[400]!],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Savings',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormat.format(totalSavings),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const Icon(Icons.savings, color: Colors.white, size: 48),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Savings Pots',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddPotScreen()),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (pots.isEmpty)
                _buildEmptyState(context)
              else
                ...pots.map((pot) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SavingsPotCard(pot: pot),
                    )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.savings_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Savings Pots Yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first savings pot to start saving',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ChallengesTab extends StatelessWidget {
  const ChallengesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final challenges = provider.savingsChallenges;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Challenges',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              _buildChallengeOption(
                context,
                '52-Week Challenge',
                'Save ₹1 in week 1, ₹2 in week 2... ₹52 in week 52',
                '₹1,378',
                Icons.calendar_month,
                Colors.purple,
                () => _startChallenge(context, ChallengeType.fiftyTwoWeek),
              ),
              const SizedBox(height: 12),
              _buildChallengeOption(
                context,
                'No-Spend Week',
                'No unnecessary spending for 7 days',
                'Variable',
                Icons.block,
                Colors.orange,
                () => _startChallenge(context, ChallengeType.noSpendWeek),
              ),
              const SizedBox(height: 12),
              _buildChallengeOption(
                context,
                'Daily ₹10 Challenge',
                'Save ₹10 every day for a year',
                '₹3,650',
                Icons.calendar_today,
                Colors.blue,
                () => _startChallenge(context, ChallengeType.dailyTen),
              ),
              const SizedBox(height: 24),
              Text(
                'Active Challenges',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              if (challenges.isEmpty)
                _buildEmptyState(context)
              else
                ...challenges.map((challenge) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ChallengeCard(challenge: challenge),
                    )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChallengeOption(
    BuildContext context,
    String title,
    String description,
    String target,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Target: $target',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  void _startChallenge(BuildContext context, ChallengeType type) {
    final provider = Provider.of<UserDataProvider>(context, listen: false);
    
    double targetAmount;
    DateTime endDate;
    
    switch (type) {
      case ChallengeType.fiftyTwoWeek:
        targetAmount = 1378;
        endDate = DateTime.now().add(const Duration(days: 364));
        break;
      case ChallengeType.noSpendWeek:
        targetAmount = 0;
        endDate = DateTime.now().add(const Duration(days: 7));
        break;
      case ChallengeType.dailyTen:
        targetAmount = 3650;
        endDate = DateTime.now().add(const Duration(days: 365));
        break;
    }

    final challenge = SavingsChallenge(
      type: type,
      targetAmount: targetAmount,
      currentAmount: 0,
      startDate: DateTime.now(),
      endDate: endDate,
    );

    provider.addSavingsChallenge(challenge);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${challenge.title} started!')),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Active Challenges',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start a challenge to boost your savings',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class RoundUpTab extends StatelessWidget {
  const RoundUpTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final settings = provider.roundUpSettings;
        final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 2);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Auto Round-Up',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Switch(
                          value: settings.isEnabled,
                          onChanged: (value) {
                            provider.updateRoundUpSettings(
                              RoundUpSettings(
                                isEnabled: value,
                                totalRoundedUp: settings.totalRoundedUp,
                                transactionCount: settings.transactionCount,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Automatically round up purchases to the nearest rupee and save the difference',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Statistics',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      'Total Saved',
                      currencyFormat.format(settings.totalRoundedUp),
                      Icons.savings,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      'Transactions',
                      settings.transactionCount.toString(),
                      Icons.receipt,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Round-up will be applied to all your transactions automatically when enabled.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.blue[900],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
