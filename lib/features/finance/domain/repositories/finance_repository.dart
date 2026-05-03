import '../../data/models/finance_models.dart';

abstract class FinanceRepository {
  Future<List<ExpenseModel>> getExpenses();
  Future<ExpenseModel> createExpense(ExpenseRequest request);
  Future<void> updateExpense(int id, ExpenseRequest request);
  Future<void> deleteExpense(int id);
  Future<double> getTotalExpenses();
  Future<List<ExpenseModel>> getRecentExpenses();
  Future<FinanceSummaryModel> getFinanceSummary();
  Future<FinanceSummaryModel> getFinanceSummaryByMonth(int month, int year);
  Future<List<MonthlyReportModel>> getMonthlyReports();
  Future<MonthlyReportModel> generateMonthlyReport(int month, int year);
  Future<List<CapitalModel>> getCapitals();
  Future<CapitalModel> createCapital(CapitalRequest request);
  Future<void> updateCapital(int id, CapitalRequest request);
  Future<void> deleteCapital(int id);
  Future<double> getTotalCapital();
  Future<List<int>> exportMonthlyReportPdf(int month, int year);
}
