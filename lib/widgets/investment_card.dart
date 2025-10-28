import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:saveup_flutter/models/investment.dart';

class InvestmentCard extends StatelessWidget {
  final Investment investment;

  const InvestmentCard({super.key, required this.investment});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final isPositive = investment.gainLoss >= 0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        investment.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getAssetTypeName(investment.assetType),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _getAssetIcon(investment.assetType),
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Value',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormat.format(investment.currentValue),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        color: isPositive ? Colors.green : Colors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isPositive ? '+' : ''}${investment.gainLossPercentage.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: isPositive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Invested',
                    currencyFormat.format(investment.amount),
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Gain/Loss',
                    currencyFormat.format(investment.gainLoss),
                    color: isPositive ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Quantity',
                    investment.quantity.toString(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  String _getAssetTypeName(AssetType type) {
    switch (type) {
      case AssetType.stocks:
        return 'Stocks';
      case AssetType.crypto:
        return 'Cryptocurrency';
      case AssetType.mutualFunds:
        return 'Mutual Funds';
      case AssetType.bonds:
        return 'Bonds';
      case AssetType.gold:
        return 'Gold';
      case AssetType.realEstate:
        return 'Real Estate';
    }
  }

  IconData _getAssetIcon(AssetType type) {
    switch (type) {
      case AssetType.stocks:
        return Icons.show_chart;
      case AssetType.crypto:
        return Icons.currency_bitcoin;
      case AssetType.mutualFunds:
        return Icons.account_balance;
      case AssetType.bonds:
        return Icons.description;
      case AssetType.gold:
        return Icons.diamond;
      case AssetType.realEstate:
        return Icons.home;
    }
  }
}
