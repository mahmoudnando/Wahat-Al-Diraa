import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/auth/data/models/auth_response.dart';
import '../../features/auth/data/models/login_request.dart';
import '../../features/auth/data/models/password_requests.dart';
import '../../features/reservations/data/models/booking.dart';
import '../../features/users/data/models/user_model.dart';
import '../../features/finance/data/models/finance_models.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // ─── Auth ────────────────────────────────────────────────────────────────
  @POST("/Auth/login")
  Future<AuthResponse> login(@Body() LoginRequest request);

  @POST("/Auth/forgot-password")
  Future<void> forgotPassword(@Body() ForgotPasswordRequest request);

  @POST("/Auth/reset-password")
  Future<void> resetPassword(@Body() ResetPasswordRequest request);

  // ─── Users ───────────────────────────────────────────────────────────────
  @GET("/Users")
  Future<List<UserModel>> getUsers();

  @GET("/Users/{id}")
  Future<UserModel> getUserById(@Path("id") int id);

  @POST("/Users")
  Future<UserModel> createUser(@Body() CreateUserRequest request);

  @PUT("/Users/{id}")
  Future<void> updateUser(
      @Path("id") int id, @Body() UpdateUserRequest request);

  @PATCH("/Users/{id}/toggle-status")
  Future<void> toggleUserStatus(@Path("id") int id);

  @DELETE("/Users/{id}")
  Future<void> deleteUser(@Path("id") int id);

  // ─── Bookings ────────────────────────────────────────────────────────────
  @GET("/Bookings")
  Future<List<Booking>> getBookings();

  @GET("/Bookings/{id}")
  Future<Booking> getBookingById(@Path("id") int id);

  @POST("/Bookings")
  Future<Booking> createBooking(@Body() BookingRequest request);

  @PUT("/Bookings/{id}")
  Future<void> updateBooking(
      @Path("id") int id, @Body() BookingRequest request);

  @DELETE("/Bookings/{id}")
  Future<void> deleteBooking(@Path("id") int id);

  @GET("/Bookings/booked-dates")
  Future<List<String>> getBookedDates();

  @GET("/Bookings/filter")
  Future<List<Booking>> filterBookings({
    @Query("from") String? from,
    @Query("to") String? to,
    @Query("status") String? status,
  });

  @GET("/Bookings/search")
  Future<List<Booking>> searchBookings(@Query("keyword") String keyword);

  // ─── Expenses ────────────────────────────────────────────────────────────
  @GET("/Expenses")
  Future<List<ExpenseModel>> getExpenses();

  @GET("/Expenses/{id}")
  Future<ExpenseModel> getExpenseById(@Path("id") int id);

  @POST("/Expenses")
  Future<ExpenseModel> createExpense(@Body() ExpenseRequest request);

  @PUT("/Expenses/{id}")
  Future<void> updateExpense(
      @Path("id") int id, @Body() ExpenseRequest request);

  @DELETE("/Expenses/{id}")
  Future<void> deleteExpense(@Path("id") int id);

  @GET("/Expenses/total")
  Future<double> getTotalExpenses();

  @GET("/Expenses/recent")
  Future<List<ExpenseModel>> getRecentExpenses();

  @GET("/Expenses/top")
  Future<List<ExpenseModel>> getTopExpenses();

  @GET("/Expenses/total-by-month")
  Future<double> getExpensesByMonth(
      @Query("month") int month, @Query("year") int year);

  // ─── Capital ─────────────────────────────────────────────────────────────
  @GET("/Capitals")
  Future<List<CapitalModel>> getCapitals();

  @POST("/Capitals")
  Future<CapitalModel> createCapital(@Body() CapitalRequest request);

  @PUT("/Capitals/{id}")
  Future<void> updateCapital(
      @Path("id") int id, @Body() CapitalRequest request);

  @DELETE("/Capitals/{id}")
  Future<void> deleteCapital(@Path("id") int id);

  @GET("/Capitals/total")
  Future<double> getTotalCapital();

  // ─── Finance ─────────────────────────────────────────────────────────────
  @GET("/Finance/summary")
  Future<FinanceSummaryModel> getFinanceSummary();

  @GET("/Finance/summary-by-month")
  Future<FinanceSummaryModel> getFinanceSummaryByMonth(
      @Query("month") int month, @Query("year") int year);

  // ─── Monthly Reports ─────────────────────────────────────────────────────
  @GET("/MonthlyReports")
  Future<List<MonthlyReportModel>> getMonthlyReports();

  @GET("/MonthlyReports/{id}")
  Future<MonthlyReportModel> getMonthlyReportById(@Path("id") int id);

  @POST("/MonthlyReports/generate")
  Future<MonthlyReportModel> generateMonthlyReport(
      @Query("month") int month, @Query("year") int year);
}
