import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/reservation_cubit.dart';
import '../widgets/add_reservation_dialog.dart';
import '../../data/models/booking.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_utils.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime _focusedDate = DateTime.now();

  void _nextMonth() => setState(
    () => _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + 1),
  );
  void _previousMonth() => setState(
    () => _focusedDate = DateTime(_focusedDate.year, _focusedDate.month - 1),
  );

  String _arabicMonth(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return BlocBuilder<ReservationCubit, ReservationState>(
      builder: (context, state) {
        if (state is ReservationLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ReservationError) {
          return Center(
            child: Text(
              state.message,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          );
        }

        final bookingMap = <String, Booking>{};
        var monthBookings = <Booking>[];
        if (state is ReservationLoaded) {
          for (var b in state.bookings) {
            if (_isCancelled(b)) continue;
            final key = b.bookingDate.toIso8601String().split('T')[0];
            bookingMap[key] = b;
          }
          monthBookings = state.bookings
              .where(
                (b) =>
                    b.bookingDate.year == _focusedDate.year &&
                    b.bookingDate.month == _focusedDate.month,
              )
              .toList();
        }

        final horizontalPadding = ResponsiveUtils.isMobile(context)
            ? 12.0
            : 40.0;
        final verticalPadding = ResponsiveUtils.isMobile(context) ? 24.0 : 60.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCalendarHeader(
                _focusedDate.month,
                _focusedDate.year,
                theme,
                context,
              ),
              const SizedBox(height: 24),
              _buildMonthStats(context, monthBookings),
              const SizedBox(height: 32),
              _buildCalendarGrid(
                _daysInMonth(_focusedDate.year, _focusedDate.month),
                _firstDayOffset(_focusedDate.year, _focusedDate.month),
                [
                  'السبت',
                  'الأحد',
                  'الاثنين',
                  'الثلاثاء',
                  'الأربعاء',
                  'الخميس',
                  'الجمعة',
                ],
                bookingMap,
                isDesktop,
                theme,
                _focusedDate.year,
                _focusedDate.month,
                context,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalendarHeader(
    int month,
    int year,
    ThemeData theme,
    BuildContext context,
  ) {
    final isMobile = ResponsiveUtils.isMobile(context);

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التقويم المتقدم',
              style: GoogleFonts.cairo(
                fontSize: ResponsiveUtils.responsiveFontSize(context, 28),
                fontWeight: FontWeight.w900,
                color: theme.colorScheme.onSurface,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'نظرة شاملة على حالة إشغال الواحة خلال ${_arabicMonth(month)} $year',
              style: GoogleFonts.cairo(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
                fontSize: ResponsiveUtils.responsiveFontSize(context, 13),
              ),
            ),
            if (isMobile) ...[
              const SizedBox(height: 16),
              _buildLegend(context),
            ],
          ],
        ),
        if (isMobile) const SizedBox(height: 32),
        Container(
          width: isMobile ? double.infinity : null,
          alignment: isMobile ? Alignment.center : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isMobile) ...[
                _buildLegend(context),
                const SizedBox(width: 24),
              ],
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMonthNavBtn(
                      Icons.arrow_forward_ios_rounded,
                      _previousMonth,
                    ),
                    SizedBox(
                      width: isMobile ? 120 : 140,
                      child: Text(
                        '${_arabicMonth(month)} $year',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w900,
                          fontSize: ResponsiveUtils.responsiveFontSize(
                            context,
                            16,
                          ),
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    _buildMonthNavBtn(
                      Icons.arrow_back_ios_new_rounded,
                      _nextMonth,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _buildLegendItem('محجوز', AppTheme.warningColor),
        _buildLegendItem('مدفوع جزئياً', AppTheme.primaryColor),
        _buildLegendItem('مدفوع بالكامل', AppTheme.successColor),
        _buildLegendItem('ملغى', AppTheme.errorColor),
        _buildLegendItem('متاح', AppTheme.successColor),
        _buildLegendItem('اليوم', AppTheme.primaryColor),
      ],
    );
  }

  Widget _buildMonthStats(BuildContext context, List<Booking> bookings) {
    final days = _daysInMonth(_focusedDate.year, _focusedDate.month);
    final activeBookings = bookings.where((b) => !_isCancelled(b)).length;
    final cancelledBookings = bookings.where(_isCancelled).length;
    final revenue = bookings.fold<double>(0, (sum, b) => sum + b.paidAmount);
    final remaining = bookings.fold<double>(
      0,
      (sum, b) => sum + (b.remainingAmount ?? 0),
    );

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildStatChip(context, 'أيام الشهر', '$days', Icons.date_range),
        _buildStatChip(
          context,
          'حجوزات نشطة',
          '$activeBookings',
          Icons.event_available_rounded,
        ),
        _buildStatChip(
          context,
          'حجوزات ملغاة',
          '$cancelledBookings',
          Icons.event_busy_rounded,
          color: AppTheme.errorColor,
        ),
        _buildStatChip(
          context,
          'مدفوع',
          '${revenue.toInt()} ريال',
          Icons.payments_rounded,
          color: AppTheme.successColor,
        ),
        _buildStatChip(
          context,
          'متبقي',
          '${remaining.toInt()} ريال',
          Icons.pending_actions_rounded,
          color: AppTheme.warningColor,
        ),
      ],
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color color = AppTheme.primaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: GoogleFonts.cairo(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.cairo(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthNavBtn(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, size: 18, color: AppTheme.primaryColor),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.05),
        padding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildCalendarGrid(
    int daysInMonth,
    int firstDayOfWeek,
    List<String> weekDays,
    Map<String, Booking> bookingMap,
    bool isDesktop,
    ThemeData theme,
    int year,
    int month,
    BuildContext context,
  ) {
    final isMobile = ResponsiveUtils.isMobile(context);

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: isMobile ? 1.5 : 2.5,
          ),
          itemCount: 7,
          itemBuilder: (_, i) => Center(
            child: Text(
              weekDays[i],
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w900,
                color: i >= 5 ? AppTheme.primaryColor : Colors.grey.shade400,
                fontSize: ResponsiveUtils.responsiveFontSize(context, 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: isDesktop ? 1.4 : (isMobile ? 0.8 : 1.1),
            crossAxisSpacing: isMobile ? 6 : 16,
            mainAxisSpacing: isMobile ? 10 : 16,
          ),
          itemCount: daysInMonth + firstDayOfWeek,
          itemBuilder: (context, index) {
            if (index < firstDayOfWeek) return const SizedBox();
            final day = index - firstDayOfWeek + 1;
            final date = DateTime(year, month, day);
            final dateKey = date.toIso8601String().split('T')[0];
            final booking = bookingMap[dateKey];
            final isBooked = booking != null && !_isCancelled(booking);
            final isToday =
                date.year == DateTime.now().year &&
                date.month == DateTime.now().month &&
                date.day == DateTime.now().day;

            return _buildDayCard(
              day,
              date,
              isBooked,
              booking,
              isToday,
              theme,
              context,
            );
          },
        ),
      ],
    );
  }

  Widget _buildDayCard(
    int day,
    DateTime date,
    bool isBooked,
    Booking? booking,
    bool isToday,
    ThemeData theme,
    BuildContext context,
  ) {
    final color = isBooked ? _bookingColor(booking) : AppTheme.successColor;
    final isMobile = ResponsiveUtils.isMobile(context);

    return GestureDetector(
      onTap: () {
        if (isBooked) {
          _showDetails(context, booking!);
        } else {
          showDialog(
            context: context,
            builder: (_) => AddReservationDialog(initialDate: date),
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isBooked
              ? color.withValues(alpha: 0.05)
              : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
          border: Border.all(
            color: isToday
                ? AppTheme.primaryColor
                : (isBooked
                      ? color.withValues(alpha: 0.2)
                      : theme.dividerColor.withValues(alpha: 0.08)),
            width: isToday ? 2.2 : 1,
          ),
          boxShadow: isToday
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.01),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (isBooked)
              Positioned(
                right: 0,
                top: 15,
                bottom: 15,
                width: 3,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(isMobile ? 6 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '$day',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            fontSize: isMobile ? 14 : 18,
                            color: isToday
                                ? AppTheme.primaryColor
                                : (isBooked
                                      ? color
                                      : theme.colorScheme.onSurface),
                            height: 1,
                          ),
                        ),
                      ),
                      if (isToday)
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  if (isBooked)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking!.customerName,
                          style: GoogleFonts.cairo(
                            fontSize: isMobile ? 8 : 12,
                            fontWeight: FontWeight.w900,
                            color: color,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _statusArabic(booking.status),
                          style: GoogleFonts.cairo(
                            fontSize: isMobile ? 8 : 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade500,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    )
                  else
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          color: AppTheme.successColor,
                          size: isMobile ? 10 : 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, Booking booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 40,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.errorColor.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: AppTheme.errorColor),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                      ),
                    ),
                    Text(
                      booking.contactNumber,
                      style: GoogleFonts.cairo(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildDetailRow('نوع الحجز', booking.bookingType),
            _buildDetailRow('اليوم', booking.dayName),
            _buildDetailRow('الحالة', _statusArabic(booking.status)),
            _buildDetailRow(
              'التاريخ',
              booking.bookingDate.toString().split(' ')[0],
            ),
            _buildDetailRow(
              'إجمالي المبلغ',
              '${booking.totalPrice.toInt()} ريال',
            ),
            _buildDetailRow(
              'المبلغ المدفوع',
              '${booking.paidAmount.toInt()} ريال',
            ),
            _buildDetailRow(
              'المبلغ المتبقي',
              '${booking.remainingAmount?.toInt()} ريال',
              isError: true,
            ),
            if (booking.notes != null && booking.notes!.isNotEmpty)
              _buildDetailRow('ملاحظات', booking.notes!),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) =>
                        AddReservationDialog(initialBooking: booking),
                  );
                },
                child: Text(
                  'تعديل الحجز',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'إغلاق التفاصيل',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  bool _isCancelled(Booking booking) {
    return _normalizedStatus(booking.status) == 'cancelled' ||
        booking.bookingStatus == BookingStatus.cancelled;
  }

  String _normalizedStatus(String? status) {
    return (status ?? '').replaceAll('_', '').toLowerCase();
  }

  Color _bookingColor(Booking? booking) {
    switch (_normalizedStatus(booking?.status)) {
      case 'paid':
        return AppTheme.successColor;
      case 'partiallypaid':
        return AppTheme.primaryColor;
      case 'cancelled':
        return AppTheme.errorColor;
      default:
        return AppTheme.warningColor;
    }
  }

  Widget _buildDetailRow(String label, String value, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w900,
              color: isError ? AppTheme.errorColor : null,
            ),
          ),
        ],
      ),
    );
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
  int _firstDayOffset(int year, int month) {
    int offset = DateTime(year, month, 1).weekday;
    return (offset + 1) % 7; // Adjusted for Saturday as first day
  }
}
