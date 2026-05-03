import '../../../../core/network/api_client.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../models/booking.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  final ApiClient _apiClient;

  ReservationRepositoryImpl(this._apiClient);

  @override
  Future<List<Booking>> getBookings() => _apiClient.getBookings();

  @override
  Future<Booking> getBookingById(int id) => _apiClient.getBookingById(id);

  @override
  Future<Booking> createBooking(BookingRequest request) =>
      _apiClient.createBooking(request);

  @override
  Future<void> updateBooking(int id, BookingRequest request) =>
      _apiClient.updateBooking(id, request);

  @override
  Future<void> deleteBooking(int id) => _apiClient.deleteBooking(id);

  @override
  Future<List<String>> getBookedDates() => _apiClient.getBookedDates();

  @override
  Future<List<Booking>> filterBookings({
    String? from,
    String? to,
    String? status,
  }) =>
      _apiClient.filterBookings(from: from, to: to, status: status);

  @override
  Future<List<Booking>> searchBookings(String keyword) =>
      _apiClient.searchBookings(keyword);
}
