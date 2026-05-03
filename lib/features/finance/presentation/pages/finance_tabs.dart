import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/finance_cubit.dart';
import '../../data/models/finance_models.dart';
import '../widgets/expense_dialog.dart';
import '../widgets/capital_dialog.dart';
import '../widgets/report_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/utils/pdf_exporter.dart';

class ExpensesTab extends StatelessWidget {
  const ExpensesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton:
          !isDesktop && MediaQuery.of(context).size.width <= 600
          ? FloatingActionButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const ExpenseDialog(),
              ),
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add_card_rounded, color: Colors.white),
            )
          : null,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 20,
          vertical: isDesktop ? 60 : 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isDesktop),
            const SizedBox(height: 48),
            Expanded(child: _buildExpensesList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'سجل المصروفات',
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 24),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                'تتبع كافة التكاليف والمصاريف التشغيلية بدقة',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => const ExpenseDialog(),
          ),
          icon: const Icon(Icons.add_card_rounded),
          label: isDesktop
              ? Text(
                  'إضافة مصروف جديد',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                )
              : const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildExpensesList(BuildContext context) {
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        if (state is FinanceLoading)
          return const Center(child: CircularProgressIndicator());
        if (state is FinanceLoaded) {
          if (state.expenses.isEmpty) return _buildEmptyState();
          return ListView.separated(
            itemCount: state.expenses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final exp = state.expenses[index];
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.outbound_rounded,
                        color: AppTheme.errorColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              exp.title,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w900,
                                fontSize: ResponsiveUtils.responsiveFontSize(
                                  context,
                                  16,
                                ),
                              ),
                            ),
                          ),
                          if (exp.category != null && exp.category!.isNotEmpty)
                            Text(
                              exp.category!,
                              style: GoogleFonts.cairo(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          Text(
                            exp.expenseDate.toString().split(' ')[0],
                            style: GoogleFonts.cairo(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: AppTheme.primaryColor,
                          ),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => ExpenseDialog(initialExpense: exp),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.errorColor,
                          ),
                          onPressed: () => _confirmDeleteExpense(context, exp),
                        ),
                      ],
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '- ${exp.amount.toInt()} ريال',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            fontSize: ResponsiveUtils.responsiveFontSize(
                              context,
                              18,
                            ),
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }
        if (state is FinanceError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد مصروفات مسجلة حالياً',
            style: GoogleFonts.cairo(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteExpense(BuildContext context, ExpenseModel exp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'تأكيد الحذف',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'هل أنت متأكد من حذف هذا المصروف؟',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () {
              final id = exp.id;
              if (id != null) {
                context.read<FinanceCubit>().deleteExpense(id);
              }
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40 : 20,
        vertical: 60,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'التقارير المالية',
                        style: GoogleFonts.cairo(
                          fontSize: ResponsiveUtils.responsiveFontSize(
                            context,
                            24,
                          ),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      'توليد التقارير الشهرية وتصديرها بصيغة PDF',
                      style: GoogleFonts.cairo(
                        fontSize: ResponsiveUtils.responsiveFontSize(
                          context,
                          12,
                        ),
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const ReportDialog(),
                ),
                icon: const Icon(Icons.analytics_outlined),
                label: isDesktop
                    ? Text(
                        'توليد تقرير جديد',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                      )
                    : const SizedBox(),
              ),
            ],
          ),
          const SizedBox(height: 48),
          Expanded(child: _buildReportsList(context)),
        ],
      ),
    );
  }

  Widget _buildReportsList(BuildContext context) {
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        if (state is FinanceLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is FinanceLoaded) {
          if (state.reports.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.separated(
            itemCount: state.reports.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final report = state.reports[index];
              return _buildReportCard(context, report);
            },
          );
        }
        if (state is FinanceError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildReportCard(BuildContext context, MonthlyReportModel report) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تقرير ${report.month}/${report.year}',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'الإيرادات: ${report.totalRevenue.toInt()} • المصروفات: ${report.totalExpenses.toInt()}',
                  style: GoogleFonts.cairo(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الصافي: ${report.netProfitOrLoss.toInt()} (${report.profitLossPercentage.toStringAsFixed(1)}%)',
                  style: GoogleFonts.cairo(
                    color: AppTheme.successColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (report.generatedByUserName != null &&
                    report.generatedByUserName!.isNotEmpty)
                  Text(
                    'تم بواسطة: ${report.generatedByUserName}',
                    style: GoogleFonts.cairo(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _exportReport(context, report),
            icon: const Icon(Icons.download_for_offline_rounded, size: 18),
            label: Text(
              'تصدير PDF',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportReport(
    BuildContext context,
    MonthlyReportModel report,
  ) async {
    try {
      final bytes = await context.read<FinanceCubit>().exportReportPdf(
        report.month,
        report.year,
      );
      if (bytes.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('فشل تصدير التقرير')));
        return;
      }

      final path = await saveAndOpenPdf(
        bytes: bytes,
        fileName: 'monthly-report-${report.year}-${report.month}.pdf',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('تم حفظ التقرير في $path')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء تصدير التقرير')),
        );
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد تقارير مولدة حالياً',
            style: GoogleFonts.cairo(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class CapitalsTab extends StatelessWidget {
  const CapitalsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton:
          !isDesktop && MediaQuery.of(context).size.width <= 600
          ? FloatingActionButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const CapitalDialog(),
              ),
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 20,
          vertical: isDesktop ? 60 : 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isDesktop),
            const SizedBox(height: 48),
            Expanded(child: _buildCapitalList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'رأس المال',
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 24),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                'تسجيل رأس المال وتتبع التغيرات المالية',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => const CapitalDialog(),
          ),
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: isDesktop
              ? Text(
                  'إضافة رأس مال',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                )
              : const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildCapitalList(BuildContext context) {
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        if (state is FinanceLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is FinanceLoaded) {
          if (state.capitals.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.separated(
            itemCount: state.capitals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final cap = state.capitals[index];
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cap.startDate.toString().split(' ')[0],
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cap.notes ?? 'بدون ملاحظات',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: AppTheme.primaryColor,
                          ),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => CapitalDialog(initialCapital: cap),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.errorColor,
                          ),
                          onPressed: () => _confirmDeleteCapital(context, cap),
                        ),
                      ],
                    ),
                    Text(
                      '${cap.amount.toInt()} ريال',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }
        if (state is FinanceError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد بيانات لرأس المال',
            style: GoogleFonts.cairo(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteCapital(BuildContext context, CapitalModel cap) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'تأكيد الحذف',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'هل أنت متأكد من حذف هذا السجل؟',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () {
              if (cap.id != null) {
                context.read<FinanceCubit>().deleteCapital(cap.id!);
              }
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
