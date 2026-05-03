import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../data/models/finance_models.dart';
import '../../../../core/network/api_error_parser.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class FinanceState extends Equatable {
  const FinanceState();
  @override
  List<Object?> get props => [];
}

class FinanceInitial extends FinanceState {}

class FinanceLoading extends FinanceState {}

class FinanceLoaded extends FinanceState {
  final List<ExpenseModel> expenses;
  final FinanceSummaryModel? summary;
  final List<MonthlyReportModel> reports;
  final List<CapitalModel> capitals;
  final bool canViewSummary;

  const FinanceLoaded({
    required this.expenses,
    required this.summary,
    required this.reports,
    required this.capitals,
    required this.canViewSummary,
  });

  @override
  List<Object?> get props => [
    expenses,
    summary,
    reports,
    capitals,
    canViewSummary,
  ];
}

class FinanceError extends FinanceState {
  final String message;
  const FinanceError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class FinanceCubit extends Cubit<FinanceState> {
  final FinanceRepository _repository;

  FinanceCubit(this._repository) : super(FinanceInitial()) {
    loadFinanceData();
  }

  Future<void> loadFinanceData() async {
    try {
      emit(FinanceLoading());
      final results = await Future.wait([
        _repository.getExpenses(),
        _repository.getMonthlyReports(),
        _repository.getCapitals(),
      ]);

      FinanceSummaryModel? summary;
      var canViewSummary = true;
      try {
        summary = await _repository.getFinanceSummary();
      } catch (e) {
        if (e is DioException && e.response?.statusCode == 403) {
          canViewSummary = false;
        } else {
          return emit(FinanceError(ApiErrorParser.parse(e)));
        }
      }

      emit(
        FinanceLoaded(
          expenses: results[0] as List<ExpenseModel>,
          summary: summary,
          reports: results[1] as List<MonthlyReportModel>,
          capitals: results[2] as List<CapitalModel>,
          canViewSummary: canViewSummary,
        ),
      );
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
    }
  }

  Future<void> createExpense(ExpenseRequest request) async {
    try {
      emit(FinanceLoading());
      await _repository.createExpense(request);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> updateExpense(int id, ExpenseRequest request) async {
    try {
      emit(FinanceLoading());
      await _repository.updateExpense(id, request);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      emit(FinanceLoading());
      await _repository.deleteExpense(id);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> createCapital(CapitalRequest request) async {
    try {
      emit(FinanceLoading());
      await _repository.createCapital(request);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> updateCapital(int id, CapitalRequest request) async {
    try {
      emit(FinanceLoading());
      await _repository.updateCapital(id, request);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> deleteCapital(int id) async {
    try {
      emit(FinanceLoading());
      await _repository.deleteCapital(id);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<void> generateReport(int month, int year) async {
    try {
      emit(FinanceLoading());
      await _repository.generateMonthlyReport(month, year);
      await loadFinanceData();
    } catch (e) {
      emit(FinanceError(ApiErrorParser.parse(e)));
      await loadFinanceData();
    }
  }

  Future<List<int>> exportReportPdf(int month, int year) async {
    return _repository.exportMonthlyReportPdf(month, year);
  }
}
