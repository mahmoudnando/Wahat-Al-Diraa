import 'package:json_annotation/json_annotation.dart';

part 'booking.g.dart';

// Matches BookingStatus enum from backend
enum BookingStatus {
  @JsonValue(0)
  booked,
  @JsonValue(1)
  partiallyPaid,
  @JsonValue(2)
  paid,
  @JsonValue(3)
  cancelled,
}

// Matches BookingResponseDto — used for GET responses
@JsonSerializable()
class Booking {
  final int? id;
  final String customerName;
  final String contactNumber;
  final DateTime bookingDate;
  final String dayName;
  final String bookingType;
  final double totalPrice;
  final double paidAmount;
  final double? remainingAmount;
  final String? status;
  final String? notes;
  final BookingStatus? bookingStatus;
  final String? createdByUserName;
  final DateTime? createdAt;

  const Booking({
    this.id,
    required this.customerName,
    required this.contactNumber,
    required this.bookingDate,
    required this.dayName,
    required this.bookingType,
    required this.totalPrice,
    required this.paidAmount,
    this.remainingAmount,
    this.status,
    this.notes,
    this.bookingStatus,
    this.createdByUserName,
    this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);

  Map<String, dynamic> toJson() => _$BookingToJson(this);
}

// Matches BookingRequestDto — used for POST/PUT
@JsonSerializable()
class BookingRequest {
  final String customerName;
  final String contactNumber;
  final DateTime bookingDate;
  final String dayName;
  final String bookingType;
  final double totalPrice;
  final double paidAmount;
  final String status;
  final BookingStatus bookingStatus;
  final String? notes;

  const BookingRequest({
    required this.customerName,
    required this.contactNumber,
    required this.bookingDate,
    required this.dayName,
    required this.bookingType,
    required this.totalPrice,
    required this.paidAmount,
    required this.status,
    required this.bookingStatus,
    this.notes,
  });

  factory BookingRequest.fromJson(Map<String, dynamic> json) =>
      _$BookingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BookingRequestToJson(this);
}
