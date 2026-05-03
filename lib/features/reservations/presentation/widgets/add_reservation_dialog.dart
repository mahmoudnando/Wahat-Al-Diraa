import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../data/models/booking.dart';
import '../cubit/reservation_cubit.dart';
import '../../../../core/theme/app_theme.dart';

class AddReservationDialog extends StatefulWidget {
  final DateTime? initialDate;
  final Booking? initialBooking;
  const AddReservationDialog({
    super.key,
    this.initialDate,
    this.initialBooking,
  });

  @override
  State<AddReservationDialog> createState() => _AddReservationDialogState();
}

class _AddReservationDialogState extends State<AddReservationDialog> {
  final _formKey = GlobalKey<FormState>();

  DateTime? _reservationDate;
  String _bookingType = 'Full Day';
  BookingStatus _bookingStatus = BookingStatus.booked;

  final _customerNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _totalPriceController = TextEditingController();
  final _paidAmountController = TextEditingController();
  final _notesController = TextEditingController();

  double _remainingAmount = 0.0;
  bool _isLoading = false;

  final List<String> _bookingTypes = [
    'Full Day',
    'Half Day',
    'Weekend',
    'Full Day - Discount',
    'Half Day - Discount',
  ];
  final List<BookingStatus> _statusOptions = [
    BookingStatus.booked,
    BookingStatus.partiallyPaid,
    BookingStatus.paid,
    BookingStatus.cancelled,
  ];

  @override
  void initState() {
    super.initState();
    final booking = widget.initialBooking;
    _reservationDate = booking?.bookingDate ?? widget.initialDate;
    if (booking != null) {
      _customerNameController.text = booking.customerName;
      _contactNumberController.text = booking.contactNumber;
      _totalPriceController.text = booking.totalPrice.toStringAsFixed(0);
      _paidAmountController.text = booking.paidAmount.toStringAsFixed(0);
      _notesController.text = booking.notes ?? '';
      _bookingType = booking.bookingType;
      _bookingStatus = _resolveStatus(booking);
    }
    _totalPriceController.addListener(_calculateRemaining);
    _paidAmountController.addListener(_calculateRemaining);
    _calculateRemaining();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _contactNumberController.dispose();
    _totalPriceController.dispose();
    _paidAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateRemaining() {
    final total = double.tryParse(_totalPriceController.text) ?? 0.0;
    final paid = double.tryParse(_paidAmountController.text) ?? 0.0;
    setState(() {
      _remainingAmount = (total - paid).clamp(0.0, double.infinity);
      if (_bookingStatus != BookingStatus.cancelled) {
        _bookingStatus = _statusFromAmounts(total, paid);
      }
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _reservationDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.secondaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _reservationDate = picked);
    }
  }

  String _getDayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[date.weekday - 1];
  }

  BookingStatus _resolveStatus(Booking booking) {
    final value = booking.status?.toLowerCase();
    switch (value) {
      case 'partiallypaid':
      case 'partially_paid':
      case 'partial':
        return BookingStatus.partiallyPaid;
      case 'paid':
        return BookingStatus.paid;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return booking.bookingStatus ?? BookingStatus.booked;
    }
  }

  BookingStatus _statusFromAmounts(double total, double paid) {
    if (paid <= 0) return BookingStatus.booked;
    if (paid < total) return BookingStatus.partiallyPaid;
    return BookingStatus.paid;
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.booked:
        return 'محجوز';
      case BookingStatus.partiallyPaid:
        return 'مدفوع جزئياً';
      case BookingStatus.paid:
        return 'مدفوع بالكامل';
      case BookingStatus.cancelled:
        return 'ملغى';
    }
  }

  String _statusValue(BookingStatus status) {
    switch (status) {
      case BookingStatus.booked:
        return 'Booked';
      case BookingStatus.partiallyPaid:
        return 'PartiallyPaid';
      case BookingStatus.paid:
        return 'Paid';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_reservationDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الرجاء تحديد تاريخ الحجز')));
      return;
    }

    setState(() => _isLoading = true);

    final request = BookingRequest(
      customerName: _customerNameController.text.trim(),
      contactNumber: _contactNumberController.text.trim(),
      bookingDate: _reservationDate!,
      dayName: _getDayName(_reservationDate!),
      bookingType: _bookingType,
      totalPrice: double.tryParse(_totalPriceController.text) ?? 0.0,
      paidAmount: double.tryParse(_paidAmountController.text) ?? 0.0,
      status: _statusValue(_bookingStatus),
      bookingStatus: _bookingStatus,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      final booking = widget.initialBooking;
      if (booking != null && booking.id != null) {
        await context.read<ReservationCubit>().updateBooking(
          booking.id!,
          request,
        );
      } else {
        await context.read<ReservationCubit>().addBooking(request);
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 550),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(theme),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel('معلومات العميل'),
                          _buildTextField(
                            _customerNameController,
                            'اسم العميل الكامل',
                            Icons.person_rounded,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            _contactNumberController,
                            'رقم الجوال الشخصي',
                            Icons.phone_iphone_rounded,
                            keyboard: TextInputType.phone,
                          ),
                          const SizedBox(height: 32),
                          _buildSectionLabel('تفاصيل الحجز'),
                          _buildDatePickerField(theme),
                          const SizedBox(height: 16),
                          _buildDropdownRow(),
                          const SizedBox(height: 32),
                          _buildSectionLabel('المالية'),
                          _buildPriceFields(),
                          const SizedBox(height: 20),
                          _buildRemainingBadge(),
                          const SizedBox(height: 32),
                          _buildSectionLabel('إضافات'),
                          _buildTextField(
                            _notesController,
                            'ملاحظات إضافية...',
                            Icons.notes_rounded,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 48),
                          _buildActions(theme),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final isEdit = widget.initialBooking != null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 40),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.add_task_rounded,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'تعديل بيانات الحجز' : 'إضافة حجز جديد',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
              Text(
                isEdit
                    ? 'حدّث البيانات بدقة قبل الحفظ'
                    : 'أدخل البيانات بدقة لإتمام العملية',
                style: GoogleFonts.cairo(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: Colors.grey),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey.withValues(alpha: 0.05),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 4),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w900,
          color: AppTheme.primaryColor,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
      validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
    );
  }

  Widget _buildDatePickerField(ThemeData theme) {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_rounded,
              color: AppTheme.primaryColor,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _reservationDate != null
                    ? '${DateFormat('yyyy-MM-dd').format(_reservationDate!)}  (${_getDayName(_reservationDate!)})'
                    : 'اختر التاريخ المفضل للحجز',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: _reservationDate != null
                      ? theme.colorScheme.onSurface
                      : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownRow() {
    return Column(
      children: [
        _buildDropdown(
          'نوع الحجز المفضل',
          _bookingType,
          _bookingTypes,
          (v) => setState(() => _bookingType = v!),
        ),
        const SizedBox(height: 16),
        _buildStatusDropdown(),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      value: value,
      items: items
          .map(
            (t) => DropdownMenuItem(
              value: t,
              child: Text(
                t,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<BookingStatus>(
      decoration: const InputDecoration(labelText: 'حالة الحجز الحالية'),
      value: _bookingStatus,
      items: _statusOptions
          .map(
            (status) => DropdownMenuItem(
              value: status,
              child: Text(
                _statusLabel(status),
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value == null) return;
        setState(() => _bookingStatus = value);
      },
    );
  }

  Widget _buildPriceFields() {
    return Column(
      children: [
        _buildTextField(
          _totalPriceController,
          'المبلغ الإجمالي المتفق عليه',
          Icons.payments_rounded,
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          _paidAmountController,
          'المبلغ المدفوع (العربون)',
          Icons.verified_rounded,
          keyboard: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildRemainingBadge() {
    final isPaid = _remainingAmount <= 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPaid
              ? [
                  AppTheme.successColor.withValues(alpha: 0.1),
                  AppTheme.successColor.withValues(alpha: 0.05),
                ]
              : [
                  AppTheme.errorColor.withValues(alpha: 0.1),
                  AppTheme.errorColor.withValues(alpha: 0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: (isPaid ? AppTheme.successColor : AppTheme.errorColor)
              .withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isPaid ? 'تم سداد المبلغ بالكامل ✅' : 'المبلغ المتبقي للتحصيل:',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              color: isPaid ? AppTheme.successColor : AppTheme.errorColor,
            ),
          ),
          Text(
            '${_remainingAmount.toInt()} ريال',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: isPaid ? AppTheme.successColor : AppTheme.errorColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(ThemeData theme) {
    final isEdit = widget.initialBooking != null;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              side: BorderSide(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              'إلغاء العملية',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              elevation: 10,
              shadowColor: AppTheme.primaryColor.withValues(alpha: 0.4),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isEdit ? 'حفظ التعديلات' : 'تأكيد وحفظ الحجز',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
