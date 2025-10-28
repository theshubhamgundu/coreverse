import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/models/analytics.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
        title: const Text('Analytics & Insights'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Spending'),
            Tab(text: 'Budget'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildSpendingTab(),
          _buildBudgetTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final healthScore = _calculateFinancialHealth(provider);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Financial Health Score Card
              _buildHealthScoreCard(healthScore),
              const SizedBox(height: 20),

              // Quick Stats
              _buildQuickStats(provider),
              const SizedBox(height: 20),

              // Savings Trend Chart
              const Text(
                'Savings Trend',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              RepaintBoundary(
                child: _buildSavingsTrendChart(provider),
              ),
              const SizedBox(height: 20),

              // Recommendations
              const Text(
                'Recommendations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...healthScore.recommendations.map((rec) => _buildRecommendationCard(rec)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpendingTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final categories = _calculateSpendingByCategory(provider);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Spending by Category Chart
              const Text(
                'Spending by Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              RepaintBoundary(
                child: _buildSpendingPieChart(categories),
              ),
              const SizedBox(height: 20),

              // Category List
              const Text(
                'Category Breakdown',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...categories.map((cat) => _buildCategoryCard(cat)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBudgetTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Add Budget Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddBudgetDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Budget'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Budget List
              if (provider.budgets.isEmpty)
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Icon(Icons.account_balance_wallet,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No budgets yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create a budget to track your spending',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              else
                ...provider.budgets.map((budget) => _buildBudgetCard(budget)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHealthScoreCard(FinancialHealthScore score) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [score.scoreColor.withOpacity(0.8), score.scoreColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Health Score',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                score.score.toStringAsFixed(0),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '/100',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 24,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  score.rating,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: score.score / 100,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(UserDataProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Savings',
            '₹${provider.totalSavings.toStringAsFixed(0)}',
            Icons.savings,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Investments',
            '₹${provider.totalInvestmentValue.toStringAsFixed(0)}',
            Icons.trending_up,
            Colors.blue,
          ),
        ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsTrendChart(UserDataProvider provider) {
    return RepaintBoundary(
      child: Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _generateTrendSpots(provider),
              isCurved: true,
              color: Colors.green,
              barWidth: 3,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.green.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  List<FlSpot> _generateTrendSpots(UserDataProvider provider) {
    // Generate sample data - in real app, this would come from historical data
    return List.generate(7, (index) {
      return FlSpot(index.toDouble(), (index * 1000 + 5000).toDouble());
    });
  }

  Widget _buildRecommendationCard(String recommendation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: Colors.blue[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              recommendation,
              style: TextStyle(color: Colors.blue[900]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingPieChart(List<SpendingCategory> categories) {
    if (categories.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text('No spending data', style: TextStyle(color: Colors.grey[600])),
      );
    }

    return RepaintBoundary(
      child: Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: PieChart(
        PieChartData(
          sections: categories.map((cat) {
            return PieChartSectionData(
              value: cat.amount,
              title: '${cat.percentage.toStringAsFixed(0)}%',
              color: cat.color,
              radius: 100,
              titleStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
      ),
    );
  }

  Widget _buildCategoryCard(SpendingCategory category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: category.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(category.icon, color: category.color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${category.percentage.toStringAsFixed(1)}% of total',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '₹${category.amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: category.color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(Budget budget) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: budget.isOverBudget ? Colors.red : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  budget.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                '₹${budget.spent.toStringAsFixed(0)} / ₹${budget.limit.toStringAsFixed(0)}',
                style: TextStyle(
                  color: budget.isOverBudget ? Colors.red : Colors.grey[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: budget.percentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              budget.isOverBudget ? Colors.red : Colors.green,
            ),
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            budget.isOverBudget
                ? 'Over budget by ₹${(-budget.remaining).toStringAsFixed(0)}'
                : 'Remaining: ₹${budget.remaining.toStringAsFixed(0)}',
            style: TextStyle(
              color: budget.isOverBudget ? Colors.red : Colors.green,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    final categoryController = TextEditingController();
    final limitController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Food, Transport',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: limitController,
              decoration: const InputDecoration(
                labelText: 'Monthly Limit',
                prefixText: '₹',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (categoryController.text.isNotEmpty &&
                  limitController.text.isNotEmpty) {
                final budget = Budget(
                  id: DateTime.now().toString(),
                  category: categoryController.text,
                  limit: double.parse(limitController.text),
                  spent: 0,
                  startDate: DateTime.now(),
                  endDate: DateTime.now().add(const Duration(days: 30)),
                );
                Provider.of<UserDataProvider>(context, listen: false)
                    .addBudget(budget);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  FinancialHealthScore _calculateFinancialHealth(UserDataProvider provider) {
    double score = 50; // Base score
    final recommendations = <String>[];

    // Factor 1: Savings ratio (30 points)
    final savingsRatio = provider.totalSavings > 0 ? 30.0 : 0.0;
    score += savingsRatio;

    // Factor 2: Investment diversification (25 points)
    final investmentScore = provider.investments.length > 3 ? 25.0 : provider.investments.length * 8.0;
    score += investmentScore;

    // Factor 3: Budget adherence (25 points)
    final budgetScore = provider.budgets.isEmpty ? 0.0 : 
        provider.budgets.where((b) => !b.isOverBudget).length / provider.budgets.length * 25;
    score += budgetScore;

    // Generate recommendations
    if (provider.totalSavings < 10000) {
      recommendations.add('Try to build an emergency fund of at least ₹10,000');
    }
    if (provider.investments.length < 3) {
      recommendations.add('Diversify your investments across different asset types');
    }
    if (provider.budgets.isEmpty) {
      recommendations.add('Create budgets to better track your spending');
    }

    String rating;
    if (score >= 80) {
      rating = 'Excellent';
    } else if (score >= 60) {
      rating = 'Good';
    } else if (score >= 40) {
      rating = 'Fair';
    } else {
      rating = 'Needs Improvement';
    }

    return FinancialHealthScore(
      score: score.clamp(0, 100),
      rating: rating,
      factors: {
        'Savings': savingsRatio,
        'Investments': investmentScore,
        'Budget': budgetScore,
      },
      recommendations: recommendations,
    );
  }

  List<SpendingCategory> _calculateSpendingByCategory(UserDataProvider provider) {
    // Sample data - in real app, calculate from transactions
    return [
      SpendingCategory(
        name: 'Food & Dining',
        amount: 5000,
        percentage: 30,
        color: Colors.orange,
        icon: Icons.restaurant,
      ),
      SpendingCategory(
        name: 'Transport',
        amount: 3000,
        percentage: 18,
        color: Colors.blue,
        icon: Icons.directions_car,
      ),
      SpendingCategory(
        name: 'Shopping',
        amount: 4000,
        percentage: 24,
        color: Colors.purple,
        icon: Icons.shopping_bag,
      ),
      SpendingCategory(
        name: 'Entertainment',
        amount: 2500,
        percentage: 15,
        color: Colors.pink,
        icon: Icons.movie,
      ),
      SpendingCategory(
        name: 'Others',
        amount: 2000,
        percentage: 13,
        color: Colors.grey,
        icon: Icons.more_horiz,
      ),
    ];
  }
}
