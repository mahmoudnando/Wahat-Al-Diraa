import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/reservation_cubit.dart';
import '../widgets/add_reservation_dialog.dart';
import '../../data/models/booking.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';

class ReservationsTab extends StatefulWidget {
  const ReservationsTab({super.key});

  @override
  State<ReservationsTab> createState() => _ReservationsTabState();
}

class _ReservationsTabState extends State<ReservationsTab> {
  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchTerm = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String? status) {
    switch (_normalizedStatus(status)) {
      case 'booked':
        return AppTheme.warningColor;
      case 'partiallypaid':
        return AppTheme.primaryColor;
      case 'paid':
        return AppTheme.successColor;
      case 'cancelled':
        return AppTheme.errorColor;
      default:
        return Colors.grey;
    }
  }

  String _statusArabic(String? status) {
    switch (_normalizedStatus(status)) {
      case 'booked':
        return 'محجوز';
      case 'partiallypaid':
        return 'مدفوع جزئياً';
      case 'paid':
        return 'مدفوع بالكامل';
      case 'cancelled':
        return 'ملغى';
      default:
        return status ?? '—';
    }
  }

  String _normalizedStatus(String? status) {
    return (status ?? '').replaceAll('_', '').toLowerCase();
  }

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
                builder: (_) => const AddReservationDialog(),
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
            _buildSearchAndFilters(context),
            const SizedBox(height: 32),
            Expanded(child: _buildMainContent(context, isDesktop)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDesktop) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'سجل الحجوزات',
                  style: GoogleFonts.cairo(
                    fontSize: ResponsiveUtils.responsiveFontSize(context, 24),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                'إدارة وتنظيم كافة الحجوزات المسجلة في واحة الدرعية',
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
        if (MediaQuery.of(context).size.width > 600)
          Hero(
            tag: 'add_booking_btn',
            child: ElevatedButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const AddReservationDialog(),
              ),
              icon: const Icon(Icons.add_rounded, size: 24),
              label: Text(
                'إضافة حجز جديد',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w900,
                  fontSize: ResponsiveUtils.responsiveFontSize(context, 14),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: 'ابحث عن عميل، رقم جوال، أو تاريخ محدد...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppTheme.primaryColor,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          hintStyle: GoogleFonts.cairo(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, bool isDesktop) {
    return BlocBuilder<ReservationCubit, ReservationState>(
      builder: (context, state) {
        if (state is ReservationLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ReservationLoaded) {
          final filtered = state.bookings.where((b) {
            if (_searchTerm.isEmpty) return true;
            final searchLower = _searchTerm.toLowerCase();
            return b.customerName.toLowerCase().contains(searchLower) ||
                b.contactNumber.contains(_searchTerm) ||
                b.bookingDate.toIso8601String().contains(_searchTerm);
          }).toList();

          if (filtered.isEmpty) {
            return _buildEmptyState();
          }

          return isDesktop
              ? _buildTableView(filtered)
              : _buildListView(filtered);
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildTableView(List<Booking> bookings) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              horizontalMargin: 32,
              columnSpacing: 48,
              headingRowHeight: 80,
              dataRowMaxHeight: 88,
              headingRowColor: WidgetStateProperty.all(
                AppTheme.secondaryColor.withValues(alpha: 0.02),
              ),
              headingTextStyle: GoogleFonts.cairo(
                fontWeight: FontWeight.w900,
                color: AppTheme.secondaryColor,
                fontSize: ResponsiveUtils.responsiveFontSize(context, 14),
              ),
              columns: const [
                DataColumn(label: Text('اسم العميل')),
                DataColumn(label: Text('تاريخ الحجز')),
                DataColumn(label: Text('نوع الحجز')),
                DataColumn(label: Text('المبلغ')),
                DataColumn(label: Text('المدفوع')),
                DataColumn(label: Text('المتبقي')),
                DataColumn(label: Text('الحالة')),
                DataColumn(label: Text('الإجراءات')),
              ],
              rows: bookings.map((b) => _buildDataRow(b)).toList(),
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildDataRow(Booking b) {
    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                b.customerName,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              Text(
                b.contactNumber,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            b.bookingDate.toIso8601String().split('T')[0],
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              b.bookingType,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            '${b.totalPrice.toInt()} ريال',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w900,
              color: AppTheme.secondaryColor,
            ),
          ),
        ),
        DataCell(
          Text(
            '${b.paidAmount.toInt()} ريال',
            style: GoogleFonts.cairo(
              color: AppTheme.successColor,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        DataCell(
          Text(
            '${(b.remainingAmount ?? 0).toInt()} ريال',
            style: GoogleFonts.cairo(
              color: (b.remainingAmount ?? 0) > 0
                  ? AppTheme.errorColor
                  : AppTheme.successColor,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        DataCell(_buildStatusBadge(b.status)),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_note_rounded,
                  color: AppTheme.primaryColor,
                ),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AddReservationDialog(initialBooking: b),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.errorColor,
                ),
                onPressed: () => _confirmDelete(context, b),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListView(List<Booking> bookings) {
    return ListView.separated(
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 20),
      itemBuilder: (context, index) => _buildBookingCard(bookings[index]),
    );
  }

  Widget _buildBookingCard(Booking b) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      b.customerName,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        fontSize: ResponsiveUtils.responsiveFontSize(
                          context,
                          18,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    b.contactNumber,
                    style: GoogleFonts.cairo(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              _buildStatusBadge(b.status),
            ],
          ),
          const Divider(height: 48),
          Row(
            children: [
              _buildCompactStat(
                'التاريخ',
                b.bookingDate.toString().split(' ')[0],
                Icons.calendar_month_rounded,
              ),
              const Spacer(),
              _buildCompactStat('النوع', b.bookingType, Icons.category_rounded),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPriceStat(
                  'الإجمالي',
                  '${b.totalPrice.toInt()}',
                  AppTheme.secondaryColor,
                ),
                _buildPriceStat(
                  'المدفوع',
                  '${b.paidAmount.toInt()}',
                  AppTheme.successColor,
                ),
                _buildPriceStat(
                  'المتبقي',
                  '${(b.remainingAmount ?? 0).toInt()}',
                  AppTheme.errorColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AddReservationDialog(initialBooking: b),
                  ),
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: Text(
                    'تعديل',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, b),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(
                    'حذف',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                    side: BorderSide(
                      color: AppTheme.errorColor.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        _statusArabic(status),
        style: GoogleFonts.cairo(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildCompactStat(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.cairo(
            color: Colors.grey,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildPriceStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$value ريال',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 80,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 24),
          Text(
            'لم نجد أي حجوزات تطابق بحثك',
            style: GoogleFonts.cairo(
              color: Colors.grey,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Booking b) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(
          'تأكيد الحذف الملكي',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'هل أنت متأكد من حذف حجز "${b.customerName}" من السجلات؟',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              context.read<ReservationCubit>().deleteBooking(b.id!);
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف نهائي',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
