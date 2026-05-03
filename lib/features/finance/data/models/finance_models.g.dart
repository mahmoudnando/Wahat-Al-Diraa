// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FinanceSummaryModel _$FinanceSummaryModelFromJson(Map<String, dynamic> json) =>
    FinanceSummaryModel(
      totalCapital: (json['totalCapital'] as num).toDouble(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalExpenses: (json['totalExpenses'] as num).toDouble(),
      availableBalance: (json['availableBalance'] as num).toDouble(),
      netProfitOrLoss: (json['netProfitOrLoss'] as num).toDouble(),
      profitLossPercentage: (json['profitLossPercentage'] as num).toDouble(),
    );

Map<String, dynamic> _$FinanceSummaryModelToJson(
  FinanceSummaryModel instance,
) => <String, dynamic>{
  'totalCapital': instance.totalCapital,
  'totalRevenue': instance.totalRevenue,
  'totalExpenses': instance.totalExpenses,
  'availableBalance': instance.availableBalance,
  'netProfitOrLoss': instance.netProfitOrLoss,
  'profitLossPercentage': instance.profitLossPercentage,
};

ExpenseModel _$ExpenseModelFromJson(Map<String, dynamic> json) => ExpenseModel(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String,
  amount: (json['amount'] as num).toDouble(),
  expenseDate: DateTime.parse(json['expenseDate'] as String),
  category: json['category'] as String?,
  notes: json['notes'] as String?,
  createdByUserName: json['createdByUserName'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ExpenseModelToJson(ExpenseModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'amount': instance.amount,
      'expenseDate': instance.expenseDate.toIso8601String(),
      'category': instance.category,
      'notes': instance.notes,
      'createdByUserName': instance.createdByUserName,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

ExpenseRequest _$ExpenseRequestFromJson(Map<String, dynamic> json) =>
    ExpenseRequest(
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      expenseDate: DateTime.parse(json['expenseDate'] as String),
      category: json['category'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$ExpenseRequestToJson(ExpenseRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'amount': instance.amount,
      'expenseDate': instance.expenseDate.toIso8601String(),
      'category': instance.category,
      'notes': instance.notes,
    };

MonthlyReportModel _$MonthlyReportModelFromJson(Map<String, dynamic> json) =>
    MonthlyReportModel(
      id: (json['id'] as num?)?.toInt(),
      month: (json['month'] as num).toInt(),
      year: (json['year'] as num).toInt(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalExpenses: (json['totalExpenses'] as num).toDouble(),
      netProfitOrLoss: (json['netProfitOrLoss'] as num).toDouble(),
      profitLossPercentage: (json['profitLossPercentage'] as num).toDouble(),
      pdfFilePath: json['pdfFilePath'] as String?,
      generatedByUserName: json['generatedByUserName'] as String?,
      generatedAt: json['generatedAt'] == null
          ? null
          : DateTime.parse(json['generatedAt'] as String),
    );

Map<String, dynamic> _$MonthlyReportModelToJson(MonthlyReportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'month': instance.month,
      'year': instance.year,
      'totalRevenue': instance.totalRevenue,
      'totalExpenses': instance.totalExpenses,
      'netProfitOrLoss': instance.netProfitOrLoss,
      'profitLossPercentage': instance.profitLossPercentage,
      'pdfFilePath': instance.pdfFilePath,
      'generatedByUserName': instance.generatedByUserName,
      'generatedAt': instance.generatedAt?.toIso8601String(),
    };

CapitalModel _$CapitalModelFromJson(Map<String, dynamic> json) => CapitalModel(
  id: (json['id'] as num?)?.toInt(),
  amount: (json['amount'] as num).toDouble(),
  startDate: DateTime.parse(json['startDate'] as String),
  notes: json['notes'] as String?,
  createdByUserName: json['createdByUserName'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CapitalModelToJson(CapitalModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amount': instance.amount,
      'startDate': instance.startDate.toIso8601String(),
      'notes': instance.notes,
      'createdByUserName': instance.createdByUserName,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

CapitalRequest _$CapitalRequestFromJson(Map<String, dynamic> json) =>
    CapitalRequest(
      amount: (json['amount'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$CapitalRequestToJson(CapitalRequest instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'startDate': instance.startDate.toIso8601String(),
      'notes': instance.notes,
    };
