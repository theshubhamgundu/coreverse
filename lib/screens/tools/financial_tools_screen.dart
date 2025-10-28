import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/models/financial_tools.dart';

class FinancialToolsScreen extends StatefulWidget {
  const FinancialToolsScreen({super.key});

  @override
  State<FinancialToolsScreen> createState() => _FinancialToolsScreenState();
}

class _FinancialToolsScreenState extends State<FinancialToolsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        title: const Text('Financial Tools'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Calculators'),
            Tab(text: 'Debt Tracker'),
            Tab(text: 'Budget Planner'),
            Tab(text: 'Tax Calculator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCalculatorsTab(),
          _buildDebtTrackerTab(),
          _buildBudgetPlannerTab(),
          _buildTaxCalculatorTab(),
        ],
      ),
    );
  }

  Widget _buildCalculatorsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildCalculatorCard(
          'EMI Calculator',
          'Calculate your loan EMI',
          Icons.calculate,
          Colors.blue,
          () => _showEMICalculator(context),
        ),
        _buildCalculatorCard(
          'SIP Calculator',
          'Plan your systematic investments',
          Icons.trending_up,
          Colors.green,
          () => _showSIPCalculator(context),
        ),
        _buildCalculatorCard(
          'Compound Interest',
          'Calculate compound interest returns',
          Icons.account_balance,
          Colors.purple,
          () => _showCompoundInterestCalculator(context),
        ),
      ],
    );
  }

  Widget _buildDebtTrackerTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddDebtDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Debt'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            Expanded(
              child: provider.debts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.credit_card_off,
                              size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No debts tracked',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add a debt to start tracking',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: provider.debts.length,
                      itemBuilder: (context, index) {
                        return _buildDebtCard(provider.debts[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBudgetPlannerTab() {
    return Consumer<UserDataProvider>(
      builder: (context, provider, _) {
        final totalBudget = provider.budgets.fold<double>(
            0, (sum, budget) => sum + budget.limit);
        final totalSpent = provider.budgets.fold<double>(
            0, (sum, budget) => sum + budget.spent);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Budget Summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo[700]!, Colors.indigo[500]!],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Budget Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Budget',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '₹${totalBudget.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Spent',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '₹${totalSpent.toStringAsFixed(0)}',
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
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: totalBudget > 0 ? totalSpent / totalBudget : 0,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Budget Tips
            const Text(
              'Budget Tips',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildTipCard(
              '50-30-20 Rule',
              '50% needs, 30% wants, 20% savings',
              Icons.pie_chart,
              Colors.blue,
            ),
            _buildTipCard(
              'Track Daily',
              'Review your spending every day',
              Icons.calendar_today,
              Colors.green,
            ),
            _buildTipCard(
              'Emergency Fund',
              'Save 3-6 months of expenses',
              Icons.security,
              Colors.orange,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaxCalculatorTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.red[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tax calculations are estimates. Consult a tax professional for accurate advice.',
                    style: TextStyle(color: Colors.red[900]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showTaxCalculator(context),
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate Income Tax'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorCard(
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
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
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDebtCard(Debt debt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  debt.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  debt.type.toString().split('.').last.toUpperCase(),
                  style: TextStyle(
                    color: Colors.orange[900],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Text(
                      '₹${debt.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remaining',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    Text(
                      '₹${debt.remainingAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: debt.progress / 100,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            '${debt.progress.toStringAsFixed(1)}% paid off',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEMICalculator(BuildContext context) {
    final principalController = TextEditingController();
    final rateController = TextEditingController();
    final yearsController = TextEditingController();
    EMIResult? result;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('EMI Calculator'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: principalController,
                  decoration: const InputDecoration(
                    labelText: 'Loan Amount',
                    prefixText: '₹',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: 'Interest Rate (% per year)',
                    suffixText: '%',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: yearsController,
                  decoration: const InputDecoration(
                    labelText: 'Loan Tenure (years)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (principalController.text.isNotEmpty &&
                        rateController.text.isNotEmpty &&
                        yearsController.text.isNotEmpty) {
                      final provider = Provider.of<UserDataProvider>(context, listen: false);
                      setState(() {
                        result = provider.calculateEMI(
                          double.parse(principalController.text),
                          double.parse(rateController.text),
                          int.parse(yearsController.text),
                        );
                      });
                    }
                  },
                  child: const Text('Calculate'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildResultRow('Monthly EMI', '₹${result!.monthlyEMI.toStringAsFixed(2)}'),
                        _buildResultRow('Total Amount', '₹${result!.totalAmount.toStringAsFixed(2)}'),
                        _buildResultRow('Total Interest', '₹${result!.totalInterest.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSIPCalculator(BuildContext context) {
    final monthlyController = TextEditingController();
    final rateController = TextEditingController();
    final yearsController = TextEditingController();
    SIPResult? result;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('SIP Calculator'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: monthlyController,
                  decoration: const InputDecoration(
                    labelText: 'Monthly Investment',
                    prefixText: '₹',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: 'Expected Return Rate (% per year)',
                    suffixText: '%',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: yearsController,
                  decoration: const InputDecoration(
                    labelText: 'Investment Period (years)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (monthlyController.text.isNotEmpty &&
                        rateController.text.isNotEmpty &&
                        yearsController.text.isNotEmpty) {
                      final provider = Provider.of<UserDataProvider>(context, listen: false);
                      setState(() {
                        result = provider.calculateSIP(
                          double.parse(monthlyController.text),
                          double.parse(rateController.text),
                          int.parse(yearsController.text),
                        );
                      });
                    }
                  },
                  child: const Text('Calculate'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildResultRow('Invested Amount', '₹${result!.investedAmount.toStringAsFixed(2)}'),
                        _buildResultRow('Estimated Returns', '₹${result!.estimatedReturns.toStringAsFixed(2)}'),
                        _buildResultRow('Total Value', '₹${result!.totalValue.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCompoundInterestCalculator(BuildContext context) {
    final principalController = TextEditingController();
    final rateController = TextEditingController();
    final yearsController = TextEditingController();
    CompoundInterestResult? result;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Compound Interest Calculator'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: principalController,
                  decoration: const InputDecoration(
                    labelText: 'Principal Amount',
                    prefixText: '₹',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: 'Interest Rate (% per year)',
                    suffixText: '%',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: yearsController,
                  decoration: const InputDecoration(
                    labelText: 'Time Period (years)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (principalController.text.isNotEmpty &&
                        rateController.text.isNotEmpty &&
                        yearsController.text.isNotEmpty) {
                      final provider = Provider.of<UserDataProvider>(context, listen: false);
                      setState(() {
                        result = provider.calculateCompoundInterest(
                          double.parse(principalController.text),
                          double.parse(rateController.text),
                          int.parse(yearsController.text),
                        );
                      });
                    }
                  },
                  child: const Text('Calculate'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.purple[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildResultRow('Principal', '₹${result!.principal.toStringAsFixed(2)}'),
                        _buildResultRow('Total Interest', '₹${result!.totalInterest.toStringAsFixed(2)}'),
                        _buildResultRow('Total Amount', '₹${result!.totalAmount.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTaxCalculator(BuildContext context) {
    final incomeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Income Tax Calculator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: incomeController,
              decoration: const InputDecoration(
                labelText: 'Annual Income',
                prefixText: '₹',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text(
              'This is a simplified calculator. Actual tax may vary based on deductions and regime.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              // Simple tax calculation logic would go here
              Navigator.pop(context);
            },
            child: const Text('Calculate'),
          ),
        ],
      ),
    );
  }

  void _showAddDebtDialog(BuildContext context) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final rateController = TextEditingController();
    DebtType selectedType = DebtType.loan;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Debt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Debt Name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(
                    labelText: 'Total Amount',
                    prefixText: '₹',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: 'Interest Rate (%)',
                    suffixText: '%',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<DebtType>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Debt Type'),
                  items: DebtType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toString().split('.').last),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedType = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    amountController.text.isNotEmpty &&
                    rateController.text.isNotEmpty) {
                  final debt = Debt(
                    id: DateTime.now().toString(),
                    name: nameController.text,
                    totalAmount: double.parse(amountController.text),
                    paidAmount: 0,
                    interestRate: double.parse(rateController.text),
                    startDate: DateTime.now(),
                    type: selectedType,
                  );
                  Provider.of<UserDataProvider>(context, listen: false).addDebt(debt);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
