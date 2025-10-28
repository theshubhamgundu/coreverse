// EMI Calculator result
class EMIResult {
  final double monthlyEMI;
  final double totalAmount;
  final double totalInterest;
  final double principal;

  EMIResult({
    required this.monthlyEMI,
    required this.totalAmount,
    required this.totalInterest,
    required this.principal,
  });
}

// SIP Calculator result
class SIPResult {
  final double investedAmount;
  final double estimatedReturns;
  final double totalValue;
  final double monthlyInvestment;
  final int years;

  SIPResult({
    required this.investedAmount,
    required this.estimatedReturns,
    required this.totalValue,
    required this.monthlyInvestment,
    required this.years,
  });
}

// Debt model
class Debt {
  final String id;
  final String name;
  final double totalAmount;
  final double paidAmount;
  final double interestRate;
  final DateTime startDate;
  final DateTime? targetDate;
  final DebtType type;

  Debt({
    required this.id,
    required this.name,
    required this.totalAmount,
    required this.paidAmount,
    required this.interestRate,
    required this.startDate,
    this.targetDate,
    required this.type,
  });

  double get remainingAmount => totalAmount - paidAmount;
  double get progress => (paidAmount / totalAmount * 100).clamp(0, 100);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'interestRate': interestRate,
        'startDate': startDate.toIso8601String(),
        'targetDate': targetDate?.toIso8601String(),
        'type': type.toString(),
      };

  factory Debt.fromJson(Map<String, dynamic> json) => Debt(
        id: json['id'],
        name: json['name'],
        totalAmount: json['totalAmount'],
        paidAmount: json['paidAmount'],
        interestRate: json['interestRate'],
        startDate: DateTime.parse(json['startDate']),
        targetDate: json['targetDate'] != null
            ? DateTime.parse(json['targetDate'])
            : null,
        type: DebtType.values.firstWhere(
          (e) => e.toString() == json['type'],
        ),
      );
}

enum DebtType { loan, creditCard, mortgage, personal, other }

// Tax calculation result
class TaxResult {
  final double grossIncome;
  final double taxableIncome;
  final double totalTax;
  final double netIncome;
  final Map<String, double> deductions;

  TaxResult({
    required this.grossIncome,
    required this.taxableIncome,
    required this.totalTax,
    required this.netIncome,
    required this.deductions,
  });
}

// Compound interest result
class CompoundInterestResult {
  final double principal;
  final double totalAmount;
  final double totalInterest;
  final double rate;
  final int years;

  CompoundInterestResult({
    required this.principal,
    required this.totalAmount,
    required this.totalInterest,
    required this.rate,
    required this.years,
  });
}
