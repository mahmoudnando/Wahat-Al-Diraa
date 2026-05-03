import 'package:json_annotation/json_annotation.dart';

part 'finance_models.g.dart';

// Matches FinanceSummaryDto from backend
@JsonSerializable()
class FinanceSummaryModel {
  final double totalCapital;
  final double totalRevenue;
  final double totalExpenses;
  final double availableBalance;
  final double netProfitOrLoss;
  final double profitLossPercentage;

  const FinanceSummaryModel({
    required this.totalCapital,
    required this.totalRevenue,
    required this.totalExpenses,
    required this.availableBalance,
    required this.netProfitOrLoss,
    required this.profitLossPercentage,
  });

  factory FinanceSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$FinanceSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceSummaryModelToJson(this);
}

// Matches ExpenseResponseDto from backend
@JsonSerializable()
class ExpenseModel {
  final int? id;
  final String title;
  final double amount;
  final DateTime expenseDate;
  final String? category;
  final String? notes;
  final String? createdByUserName;
  final DateTime? createdAt;

  const ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.expenseDate,
    this.category,
    this.notes,
    this.createdByUserName,
    this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseModelToJson(this);
}

// Matches ExpenseDto (request) from backend
@JsonSerializable()
class ExpenseRequest {
  final String title;
  final double amount;
  final DateTime expenseDate;
  final String? category;
  final String? notes;

  const ExpenseRequest({
    required this.title,
    required this.amount,
    required this.expenseDate,
    this.category,
    this.notes,
  });

  factory ExpenseRequest.fromJson(Map<String, dynamic> json) =>
      _$ExpenseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseRequestToJson(this);
}

// Matches MonthlyReport model from backend
@JsonSerializable()
class MonthlyReportModel {
  final int? id;
  final int month;
  final int year;
  final double totalRevenue;
  final double totalExpenses;
  final double netProfitOrLoss;
  final double profitLossPercentage;
  final String? pdfFilePath;
  final String? generatedByUserName;
  final DateTime? generatedAt;

  const MonthlyReportModel({
    this.id,
    required this.month,
    required this.year,
    required this.totalRevenue,
    required this.totalExpenses,
    required this.netProfitOrLoss,
    required this.profitLossPercentage,
    this.pdfFilePath,
    this.generatedByUserName,
    this.generatedAt,
  });

  factory MonthlyReportModel.fromJson(Map<String, dynamic> json) =>
      _$MonthlyReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$MonthlyReportModelToJson(this);
}

// Matches Capital model from backend
@JsonSerializable()
class CapitalModel {
  final int? id;
  final double amount;
  final DateTime startDate;
  final String? notes;
  final String? createdByUserName;
  final DateTime? createdAt;

  const CapitalModel({
    this.id,
    required this.amount,
    required this.startDate,
    this.notes,
    this.createdByUserName,
    this.createdAt,
  });

  factory CapitalModel.fromJson(Map<String, dynamic> json) =>
      _$CapitalModelFromJson(json);

  Map<String, dynamic> toJson() => _$CapitalModelToJson(this);
}

@JsonSerializable()
class CapitalRequest {
  final double amount;
  final DateTime startDate;
  final String? notes;

  const CapitalRequest({
    required this.amount,
    required this.startDate,
    this.notes,
  });

  factory CapitalRequest.fromJson(Map<String, dynamic> json) =>
      _$CapitalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CapitalRequestToJson(this);
}
