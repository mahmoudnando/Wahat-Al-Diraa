import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../../data/models/booking.dart';
import '../../../../core/network/api_error_parser.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class ReservationState extends Equatable {
  const ReservationState();
  @override
  List<Object?> get props => [];
}

class ReservationInitial extends ReservationState {}

class ReservationLoading extends ReservationState {}

class ReservationLoaded extends ReservationState {
  final List<Booking> bookings;
  const ReservationLoaded(this.bookings);
  @override
  List<Object?> get props => [bookings];
}

class ReservationError extends ReservationState {
  final String message;
  const ReservationError(this.message);
  @override
  List<Object?> get props => [message];
}

class ReservationActionSuccess extends ReservationState {
  final String message;
  const ReservationActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class ReservationCubit extends Cubit<ReservationState> {
  final ReservationRepository _repository;

  ReservationCubit(this._repository) : super(ReservationInitial()) {
    loadBookings();
  }

  Future<void> loadBookings() async {
    try {
      emit(ReservationLoading());
      final bookings = await _repository.getBookings();
      emit(ReservationLoaded(bookings));
    } catch (e) {
      emit(ReservationError(_parseError(e)));
    }
  }

  Future<void> addBooking(BookingRequest request) async {
    try {
      emit(ReservationLoading());
      await _repository.createBooking(request);
      await loadBookings();
    } catch (e) {
      final message = _parseError(e);
      emit(ReservationError(message));
      await loadBookings();
      throw message;
    }
  }

  Future<void> updateBooking(int id, BookingRequest request) async {
    try {
      emit(ReservationLoading());
      await _repository.updateBooking(id, request);
      await loadBookings();
    } catch (e) {
      final message = _parseError(e);
      emit(ReservationError(message));
      await loadBookings();
      throw message;
    }
  }

  Future<void> deleteBooking(int id) async {
    try {
      emit(ReservationLoading());
      await _repository.deleteBooking(id);
      await loadBookings();
    } catch (e) {
      emit(ReservationError(_parseError(e)));
      await loadBookings();
    }
  }

  Future<List<String>> getBookedDates() async {
    try {
      return await _repository.getBookedDates();
    } catch (e) {
      return [];
    }
  }

  Future<void> searchBookings(String keyword) async {
    try {
      emit(ReservationLoading());
      final results = await _repository.searchBookings(keyword);
      emit(ReservationLoaded(results));
    } catch (e) {
      emit(ReservationError(_parseError(e)));
    }
  }

  String _parseError(dynamic e) {
    final message = ApiErrorParser.parse(
      e,
      statusMessages: {
        400: 'بيانات غير صحيحة أو اليوم محجوز بالفعل.',
        401: 'انتهت الجلسة. يرجى تسجيل الدخول مجدداً.',
      },
    );

    if (message.contains('already booked')) {
      return 'هذا اليوم محجوز بالفعل! اختر تاريخاً آخر.';
    }
    if (message.contains('Paid amount')) {
      return 'المبلغ المدفوع لا يمكن أن يتجاوز الإجمالي.';
    }
    return message;
  }
}
