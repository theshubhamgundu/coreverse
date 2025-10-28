import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:saveup_flutter/models/social.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';

class CreateChallengeScreen extends StatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _opponentController = TextEditingController();
  final _stakesController = TextEditingController();
  
  ChallengeCategory _category = ChallengeCategory.savings;
  ChallengeDuration _duration = ChallengeDuration.oneWeek;
  bool _hasStakes = false;

  @override
  void dispose() {
    _opponentController.dispose();
    _stakesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<UserDataProvider>(context, listen: false);
      
      final now = DateTime.now();
      DateTime endDate;
      switch (_duration) {
        case ChallengeDuration.oneWeek:
          endDate = now.add(const Duration(days: 7));
          break;
        case ChallengeDuration.twoWeeks:
          endDate = now.add(const Duration(days: 14));
          break;
        case ChallengeDuration.oneMonth:
          endDate = now.add(const Duration(days: 30));
          break;
      }

      final challenge = FriendChallenge(
        challengerId: provider.username,
        opponentId: _opponentController.text,
        category: _category,
        duration: _duration,
        stakes: _hasStakes ? double.parse(_stakesController.text) : null,
        startDate: now,
        endDate: endDate,
      );

      await provider.addFriendChallenge(challenge);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Challenge created successfully')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Challenge'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _opponentController,
                decoration: InputDecoration(
                  labelText: 'Opponent Username',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter opponent username';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ChallengeCategory>(
                value: _category,
                decoration: InputDecoration(
                  labelText: 'Challenge Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: ChallengeCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(_getCategoryName(category)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ChallengeDuration>(
                value: _duration,
                decoration: InputDecoration(
                  labelText: 'Duration',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: ChallengeDuration.values.map((duration) {
                  return DropdownMenuItem(
                    value: duration,
                    child: Text(_getDurationName(duration)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _duration = value!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Add Stakes'),
                subtitle: const Text('Winner takes all'),
                value: _hasStakes,
                onChanged: (value) => setState(() => _hasStakes = value),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              if (_hasStakes) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _stakesController,
                  decoration: InputDecoration(
                    labelText: 'Stakes Amount (₹)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (_hasStakes && (value == null || value.isEmpty)) {
                      return 'Please enter stakes amount';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _handleSubmit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Create Challenge'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getCategoryName(ChallengeCategory category) {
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

  String _getDurationName(ChallengeDuration duration) {
    switch (duration) {
      case ChallengeDuration.oneWeek:
        return '1 Week';
      case ChallengeDuration.twoWeeks:
        return '2 Weeks';
      case ChallengeDuration.oneMonth:
        return '1 Month';
    }
  }
}
