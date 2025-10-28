import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:saveup_flutter/models/savings.dart';

class SavingsPotCard extends StatelessWidget {
  final SavingsPot pot;

  const SavingsPotCard({super.key, required this.pot});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final progress = pot.progress.clamp(0.0, 100.0);

    return Card(
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              pot.color.withOpacity(0.1),
              pot.color.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pot.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getIconData(pot.icon),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      pot.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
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
                        'Current',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(pot.currentAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Target',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(pot.targetAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 12,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(pot.color),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${progress.toStringAsFixed(1)}% saved',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: pot.color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData(PotIcon icon) {
    switch (icon) {
      case PotIcon.piggyBank:
        return Icons.savings;
      case PotIcon.home:
        return Icons.home;
      case PotIcon.car:
        return Icons.directions_car;
      case PotIcon.vacation:
        return Icons.beach_access;
      case PotIcon.education:
        return Icons.school;
      case PotIcon.emergency:
        return Icons.emergency;
      case PotIcon.gift:
        return Icons.card_giftcard;
      case PotIcon.shopping:
        return Icons.shopping_bag;
    }
  }
}
