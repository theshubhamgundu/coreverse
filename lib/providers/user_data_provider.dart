import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saveup_flutter/models/investment.dart';
import 'package:saveup_flutter/models/savings.dart';
import 'package:saveup_flutter/models/social.dart';
import 'package:saveup_flutter/models/analytics.dart';
import 'package:saveup_flutter/models/gamification.dart';
import 'package:saveup_flutter/models/financial_tools.dart';

class UserDataProvider extends ChangeNotifier {
  List<Investment> _investments = [];
  List<InvestmentGoal> _investmentGoals = [];
  List<SavingsPot> _savingsPots = [];
  List<SavingsChallenge> _savingsChallenges = [];
  List<SavingsGroup> _savingsGroups = [];
  List<FriendChallenge> _friendChallenges = [];
  RoundUpSettings _roundUpSettings = RoundUpSettings();
  bool _isAuthenticated = false;
  String _username = '';
  
  // Analytics data
  List<Transaction> _transactions = [];
  List<Budget> _budgets = [];
  
  // Gamification data
  List<Achievement> _achievements = [];
  UserLevel _userLevel = UserLevel(level: 1, currentXP: 0, xpForNextLevel: 100, title: 'Beginner');
  List<DailyQuest> _dailyQuests = [];
  UserStats _userStats = UserStats(
    totalSavings: 0,
    totalInvestments: 0,
    streakDays: 0,
    totalTransactions: 0,
    achievementsUnlocked: 0,
    coins: 0,
  );
  
  // Financial tools data
  List<Debt> _debts = [];
  
  // Performance optimization
  Timer? _saveTimer;
  bool _isDirty = false;
  
  // Cached calculations
  double? _cachedTotalSavings;
  double? _cachedTotalInvestmentValue;
  double? _cachedTotalInvestmentGain;

  // Getters
  List<Investment> get investments => _investments;
  List<InvestmentGoal> get investmentGoals => _investmentGoals;
  List<SavingsPot> get savingsPots => _savingsPots;
  List<SavingsChallenge> get savingsChallenges => _savingsChallenges;
  List<SavingsGroup> get savingsGroups => _savingsGroups;
  List<FriendChallenge> get friendChallenges => _friendChallenges;
  RoundUpSettings get roundUpSettings => _roundUpSettings;
  bool get isAuthenticated => _isAuthenticated;
  String get username => _username;
  
  // Analytics getters
  List<Transaction> get transactions => _transactions;
  List<Budget> get budgets => _budgets;
  
  // Gamification getters
  List<Achievement> get achievements => _achievements;
  UserLevel get userLevel => _userLevel;
  List<DailyQuest> get dailyQuests => _dailyQuests;
  UserStats get userStats => _userStats;
  
  // Financial tools getters
  List<Debt> get debts => _debts;

  double get totalInvestmentValue {
    _cachedTotalInvestmentValue ??= 
        _investments.fold<double>(0.0, (sum, inv) => sum + inv.currentValue);
    return _cachedTotalInvestmentValue!;
  }
  
  double get totalInvestmentGain {
    _cachedTotalInvestmentGain ??= 
        _investments.fold<double>(0.0, (sum, inv) => sum + inv.gainLoss);
    return _cachedTotalInvestmentGain!;
  }
  
  double get totalSavings {
    _cachedTotalSavings ??= 
        _savingsPots.fold<double>(0.0, (sum, pot) => sum + pot.currentAmount);
    return _cachedTotalSavings!;
  }
  
  // Clear cache when data changes
  void _clearCache() {
    _cachedTotalSavings = null;
    _cachedTotalInvestmentValue = null;
    _cachedTotalInvestmentGain = null;
  }
  
  // Batch save with debouncing
  void _scheduleSave() {
    _isDirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () async {
      if (_isDirty) {
        await _saveData();
        _isDirty = false;
      }
    });
  }
  
  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  UserDataProvider() {
    _loadData();
  }

  // Load data from SharedPreferences
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    _username = prefs.getString('username') ?? '';

    // Load investments
    final investmentsJson = prefs.getString('investments');
    if (investmentsJson != null) {
      final List<dynamic> decoded = jsonDecode(investmentsJson);
      _investments = decoded.map((e) => Investment.fromJson(e)).toList();
    }

    // Load investment goals
    final goalsJson = prefs.getString('investment_goals');
    if (goalsJson != null) {
      final List<dynamic> decoded = jsonDecode(goalsJson);
      _investmentGoals = decoded.map((e) => InvestmentGoal.fromJson(e)).toList();
    }

    // Load savings pots
    final potsJson = prefs.getString('savings_pots');
    if (potsJson != null) {
      final List<dynamic> decoded = jsonDecode(potsJson);
      _savingsPots = decoded.map((e) => SavingsPot.fromJson(e)).toList();
    }

    // Load savings challenges
    final challengesJson = prefs.getString('savings_challenges');
    if (challengesJson != null) {
      final List<dynamic> decoded = jsonDecode(challengesJson);
      _savingsChallenges = decoded.map((e) => SavingsChallenge.fromJson(e)).toList();
    }

    // Load savings groups
    final groupsJson = prefs.getString('savings_groups');
    if (groupsJson != null) {
      final List<dynamic> decoded = jsonDecode(groupsJson);
      _savingsGroups = decoded.map((e) => SavingsGroup.fromJson(e)).toList();
    }

    // Load friend challenges
    final friendChallengesJson = prefs.getString('friend_challenges');
    if (friendChallengesJson != null) {
      final List<dynamic> decoded = jsonDecode(friendChallengesJson);
      _friendChallenges = decoded.map((e) => FriendChallenge.fromJson(e)).toList();
    }

    // Load round-up settings
    final roundUpJson = prefs.getString('round_up_settings');
    if (roundUpJson != null) {
      _roundUpSettings = RoundUpSettings.fromJson(jsonDecode(roundUpJson));
    }

    notifyListeners();
  }

  // Save data to SharedPreferences
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setBool('is_authenticated', _isAuthenticated);
    await prefs.setString('username', _username);
    await prefs.setString('investments', jsonEncode(_investments.map((e) => e.toJson()).toList()));
    await prefs.setString('investment_goals', jsonEncode(_investmentGoals.map((e) => e.toJson()).toList()));
    await prefs.setString('savings_pots', jsonEncode(_savingsPots.map((e) => e.toJson()).toList()));
    await prefs.setString('savings_challenges', jsonEncode(_savingsChallenges.map((e) => e.toJson()).toList()));
    await prefs.setString('savings_groups', jsonEncode(_savingsGroups.map((e) => e.toJson()).toList()));
    await prefs.setString('friend_challenges', jsonEncode(_friendChallenges.map((e) => e.toJson()).toList()));
    await prefs.setString('round_up_settings', jsonEncode(_roundUpSettings.toJson()));
  }

  // Authentication
  Future<void> login(String username, String password) async {
    // Simple authentication for demo
    _isAuthenticated = true;
    _username = username;
    await _saveData();
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _username = '';
    await _saveData();
    notifyListeners();
  }

  // Investment methods
  Future<void> addInvestment(Investment investment) async {
    _investments.add(investment);
    _clearCache();
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateInvestment(Investment investment) async {
    final index = _investments.indexWhere((i) => i.id == investment.id);
    if (index != -1) {
      _investments[index] = investment;
      _clearCache();
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> deleteInvestment(String id) async {
    _investments.removeWhere((i) => i.id == id);
    _clearCache();
    _scheduleSave();
    notifyListeners();
  }

  Future<void> addInvestmentGoal(InvestmentGoal goal) async {
    _investmentGoals.add(goal);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateInvestmentGoal(InvestmentGoal goal) async {
    final index = _investmentGoals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _investmentGoals[index] = goal;
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> deleteInvestmentGoal(String id) async {
    _investmentGoals.removeWhere((g) => g.id == id);
    _scheduleSave();
    notifyListeners();
  }

  // Savings methods
  Future<void> addSavingsPot(SavingsPot pot) async {
    _savingsPots.add(pot);
    _clearCache();
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateSavingsPot(SavingsPot pot) async {
    final index = _savingsPots.indexWhere((p) => p.id == pot.id);
    if (index != -1) {
      _savingsPots[index] = pot;
      _clearCache();
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> deleteSavingsPot(String id) async {
    _savingsPots.removeWhere((p) => p.id == id);
    _clearCache();
    _scheduleSave();
    notifyListeners();
  }

  Future<void> addSavingsChallenge(SavingsChallenge challenge) async {
    _savingsChallenges.add(challenge);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateSavingsChallenge(SavingsChallenge challenge) async {
    final index = _savingsChallenges.indexWhere((c) => c.id == challenge.id);
    if (index != -1) {
      _savingsChallenges[index] = challenge;
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> updateRoundUpSettings(RoundUpSettings settings) async {
    _roundUpSettings = settings;
    _scheduleSave();
    notifyListeners();
  }
  
  // Round-up logic: rounds to nearest multiple of 5
  double calculateRoundUp(double amount) {
    // Round up to nearest multiple of 5
    final roundedAmount = (amount / 5).ceil() * 5.0;
    return roundedAmount - amount;
  }
  
  // Apply round-up to a transaction
  Future<void> applyRoundUp(double transactionAmount) async {
    if (!_roundUpSettings.isEnabled) return;
    
    final roundUpAmount = calculateRoundUp(transactionAmount);
    
    if (roundUpAmount > 0) {
      _roundUpSettings = RoundUpSettings(
        isEnabled: _roundUpSettings.isEnabled,
        totalRoundedUp: _roundUpSettings.totalRoundedUp + roundUpAmount,
        transactionCount: _roundUpSettings.transactionCount + 1,
      );
      
      _scheduleSave();
      notifyListeners();
    }
  }

  // Social methods
  Future<void> addSavingsGroup(SavingsGroup group) async {
    _savingsGroups.add(group);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateSavingsGroup(SavingsGroup group) async {
    final index = _savingsGroups.indexWhere((g) => g.id == group.id);
    if (index != -1) {
      _savingsGroups[index] = group;
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> addFriendChallenge(FriendChallenge challenge) async {
    _friendChallenges.add(challenge);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateFriendChallenge(FriendChallenge challenge) async {
    final index = _friendChallenges.indexWhere((c) => c.id == challenge.id);
    if (index != -1) {
      _friendChallenges[index] = challenge;
      _scheduleSave();
      notifyListeners();
    }
  }

  // Analytics methods
  Future<void> addTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    _userStats = UserStats(
      totalSavings: _userStats.totalSavings,
      totalInvestments: _userStats.totalInvestments,
      streakDays: _userStats.streakDays,
      totalTransactions: _userStats.totalTransactions + 1,
      achievementsUnlocked: _userStats.achievementsUnlocked,
      coins: _userStats.coins,
    );
    _scheduleSave();
    notifyListeners();
  }

  Future<void> addBudget(Budget budget) async {
    _budgets.add(budget);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateBudget(Budget budget) async {
    final index = _budgets.indexWhere((b) => b.id == budget.id);
    if (index != -1) {
      _budgets[index] = budget;
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> deleteBudget(String id) async {
    _budgets.removeWhere((b) => b.id == id);
    _scheduleSave();
    notifyListeners();
  }

  // Gamification methods
  Future<void> unlockAchievement(String achievementId) async {
    final index = _achievements.indexWhere((a) => a.id == achievementId);
    if (index != -1 && !_achievements[index].isUnlocked) {
      final achievement = _achievements[index];
      _achievements[index] = Achievement(
        id: achievement.id,
        name: achievement.name,
        description: achievement.description,
        icon: achievement.icon,
        color: achievement.color,
        points: achievement.points,
        isUnlocked: true,
        unlockedDate: DateTime.now(),
        category: achievement.category,
      );
      
      // Add XP and coins
      _userLevel = UserLevel(
        level: _userLevel.level,
        currentXP: _userLevel.currentXP + achievement.points,
        xpForNextLevel: _userLevel.xpForNextLevel,
        title: _userLevel.title,
      );
      
      _userStats = UserStats(
        totalSavings: _userStats.totalSavings,
        totalInvestments: _userStats.totalInvestments,
        streakDays: _userStats.streakDays,
        totalTransactions: _userStats.totalTransactions,
        achievementsUnlocked: _userStats.achievementsUnlocked + 1,
        coins: _userStats.coins + achievement.points,
      );
      
      // Check for level up
      if (_userLevel.currentXP >= _userLevel.xpForNextLevel) {
        _levelUp();
      }
      
      _scheduleSave();
      notifyListeners();
    }
  }

  void _levelUp() {
    final newLevel = _userLevel.level + 1;
    final newXPRequired = (newLevel * 100 * 1.5).toInt();
    _userLevel = UserLevel(
      level: newLevel,
      currentXP: _userLevel.currentXP - _userLevel.xpForNextLevel,
      xpForNextLevel: newXPRequired,
      title: _userLevel.levelTitle,
    );
  }

  Future<void> completeQuest(String questId) async {
    final index = _dailyQuests.indexWhere((q) => q.id == questId);
    if (index != -1 && !_dailyQuests[index].isCompleted) {
      final quest = _dailyQuests[index];
      _dailyQuests[index] = DailyQuest(
        id: quest.id,
        title: quest.title,
        description: quest.description,
        xpReward: quest.xpReward,
        coinReward: quest.coinReward,
        isCompleted: true,
        type: quest.type,
        progress: quest.target,
        target: quest.target,
      );
      
      // Add rewards
      _userLevel = UserLevel(
        level: _userLevel.level,
        currentXP: _userLevel.currentXP + quest.xpReward,
        xpForNextLevel: _userLevel.xpForNextLevel,
        title: _userLevel.title,
      );
      
      _userStats = UserStats(
        totalSavings: _userStats.totalSavings,
        totalInvestments: _userStats.totalInvestments,
        streakDays: _userStats.streakDays,
        totalTransactions: _userStats.totalTransactions,
        achievementsUnlocked: _userStats.achievementsUnlocked,
        coins: _userStats.coins + quest.coinReward,
      );
      
      if (_userLevel.currentXP >= _userLevel.xpForNextLevel) {
        _levelUp();
      }
      
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> updateQuestProgress(String questId, int progress) async{
    final index = _dailyQuests.indexWhere((q) => q.id == questId);
    if (index != -1) {
      final quest = _dailyQuests[index];
      _dailyQuests[index] = DailyQuest(
        id: quest.id,
        title: quest.title,
        description: quest.description,
        xpReward: quest.xpReward,
        coinReward: quest.coinReward,
        isCompleted: quest.isCompleted,
        type: quest.type,
        progress: progress,
        target: quest.target,
      );
      
      if (progress >= quest.target && !quest.isCompleted) {
        await completeQuest(questId);
      } else {
        _scheduleSave();
        notifyListeners();
      }
    }
  }

  // Financial tools methods
  Future<void> addDebt(Debt debt) async {
    _debts.add(debt);
    _scheduleSave();
    notifyListeners();
  }

  Future<void> updateDebt(Debt debt) async {
    final index = _debts.indexWhere((d) => d.id == debt.id);
    if (index != -1) {
      _debts[index] = debt;
      _scheduleSave();
      notifyListeners();
    }
  }

  Future<void> deleteDebt(String id) async {
    _debts.removeWhere((d) => d.id == id);
    _scheduleSave();
    notifyListeners();
  }

  // Calculator methods
  EMIResult calculateEMI(double principal, double rate, int years) {
    final monthlyRate = rate / 12 / 100;
    final months = years * 12;
    final emi = (principal * monthlyRate * pow(1 + monthlyRate, months)) /
        (pow(1 + monthlyRate, months) - 1);
    final totalAmount = emi * months;
    final totalInterest = totalAmount - principal;

    return EMIResult(
      monthlyEMI: emi,
      totalAmount: totalAmount,
      totalInterest: totalInterest,
      principal: principal,
    );
  }

  SIPResult calculateSIP(double monthlyInvestment, double rate, int years) {
    final monthlyRate = rate / 12 / 100;
    final months = years * 12;
    final investedAmount = monthlyInvestment * months;
    final futureValue = monthlyInvestment *
        ((pow(1 + monthlyRate, months) - 1) / monthlyRate) *
        (1 + monthlyRate);
    final estimatedReturns = futureValue - investedAmount;

    return SIPResult(
      investedAmount: investedAmount,
      estimatedReturns: estimatedReturns,
      totalValue: futureValue,
      monthlyInvestment: monthlyInvestment,
      years: years,
    );
  }

  CompoundInterestResult calculateCompoundInterest(
      double principal, double rate, int years) {
    final amount = principal * pow(1 + rate / 100, years);
    final interest = amount - principal;

    return CompoundInterestResult(
      principal: principal,
      totalAmount: amount,
      totalInterest: interest,
      rate: rate,
      years: years,
    );
  }
}
