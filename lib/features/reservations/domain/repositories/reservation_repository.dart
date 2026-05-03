import '../../data/models/booking.dart';

abstract class ReservationRepository {
  Future<List<Booking>> getBookings();
  Future<Booking> getBookingById(int id);
  Future<Booking> createBooking(BookingRequest request);
  Future<void> updateBooking(int id, BookingRequest request);
  Future<void> deleteBooking(int id);
  Future<List<String>> getBookedDates();
  Future<List<Booking>> filterBookings({String? from, String? to, String? status});
  Future<List<Booking>> searchBookings(String keyword);
}
