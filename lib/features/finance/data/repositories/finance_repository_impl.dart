import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_factory.dart';
import '../../domain/repositories/finance_repository.dart';
import '../models/finance_models.dart';
import 'package:dio/dio.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final ApiClient _apiClient;

  FinanceRepositoryImpl(this._apiClient);

  @override
  Future<List<ExpenseModel>> getExpenses() => _apiClient.getExpenses();

  @override
  Future<ExpenseModel> createExpense(ExpenseRequest request) =>
      _apiClient.createExpense(request);

  @override
  Future<void> updateExpense(int id, ExpenseRequest request) =>
      _apiClient.updateExpense(id, request);

  @override
  Future<void> deleteExpense(int id) => _apiClient.deleteExpense(id);

  @override
  Future<double> getTotalExpenses() => _apiClient.getTotalExpenses();

  @override
  Future<List<ExpenseModel>> getRecentExpenses() =>
      _apiClient.getRecentExpenses();

  @override
  Future<FinanceSummaryModel> getFinanceSummary() =>
      _apiClient.getFinanceSummary();

  @override
  Future<FinanceSummaryModel> getFinanceSummaryByMonth(int month, int year) =>
      _apiClient.getFinanceSummaryByMonth(month, year);

  @override
  Future<List<MonthlyReportModel>> getMonthlyReports() =>
      _apiClient.getMonthlyReports();

  @override
  Future<MonthlyReportModel> generateMonthlyReport(int month, int year) =>
      _apiClient.generateMonthlyReport(month, year);

  @override
  Future<List<CapitalModel>> getCapitals() => _apiClient.getCapitals();

  @override
  Future<CapitalModel> createCapital(CapitalRequest request) =>
      _apiClient.createCapital(request);

  @override
  Future<void> updateCapital(int id, CapitalRequest request) =>
      _apiClient.updateCapital(id, request);

  @override
  Future<void> deleteCapital(int id) => _apiClient.deleteCapital(id);

  @override
  Future<double> getTotalCapital() => _apiClient.getTotalCapital();

  @override
  Future<List<int>> exportMonthlyReportPdf(int month, int year) async {
    final dio = await DioFactory.getDio();
    final response = await dio.get<List<int>>(
      '/MonthlyReports/export-pdf',
      queryParameters: {'month': month, 'year': year},
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data ?? <int>[];
  }
}
