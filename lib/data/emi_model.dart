class EmiModel {
  final int? id;
  final String purpose;
  final double principal;
  final double annualRate;
  final int tenureMonths;
  final double emi;
  final double totalInterest;
  final double totalPayment;
  final int createdAt; // epoch millis


  EmiModel({
    this.id,
    required this.purpose,
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
    required this.emi,
    required this.totalInterest,
    required this.totalPayment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'purpose': purpose,
    'principal': principal,
    'annualRate': annualRate,
    'tenureMonths': tenureMonths,
    'emi': emi,
    'totalInterest': totalInterest,
    'totalPayment': totalPayment,
    'createdAt': createdAt,
  };

  factory EmiModel.fromMap(Map<String, dynamic> map) => EmiModel(
    id: map['id'] as int?,
    purpose: (map['purpose'] ?? 'Home Loan') as String,
    principal: (map['principal'] as num).toDouble(),
    annualRate: (map['annualRate'] as num).toDouble(),
    tenureMonths: map['tenureMonths'] as int,
    emi: (map['emi'] as num).toDouble(),
    totalInterest: (map['totalInterest'] as num).toDouble(),
    totalPayment: (map['totalPayment'] as num).toDouble(),
    createdAt: map['createdAt'] as int,
  );
}