// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Booking _$BookingFromJson(Map<String, dynamic> json) => Booking(
  id: (json['id'] as num?)?.toInt(),
  customerName: json['customerName'] as String,
  contactNumber: json['contactNumber'] as String,
  bookingDate: DateTime.parse(json['bookingDate'] as String),
  dayName: json['dayName'] as String,
  bookingType: json['bookingType'] as String,
  totalPrice: (json['totalPrice'] as num).toDouble(),
  paidAmount: (json['paidAmount'] as num).toDouble(),
  remainingAmount: (json['remainingAmount'] as num?)?.toDouble(),
  status: json['status'] as String?,
  notes: json['notes'] as String?,
  bookingStatus: $enumDecodeNullable(
    _$BookingStatusEnumMap,
    json['bookingStatus'],
  ),
  createdByUserName: json['createdByUserName'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$BookingToJson(Booking instance) => <String, dynamic>{
  'id': instance.id,
  'customerName': instance.customerName,
  'contactNumber': instance.contactNumber,
  'bookingDate': instance.bookingDate.toIso8601String(),
  'dayName': instance.dayName,
  'bookingType': instance.bookingType,
  'totalPrice': instance.totalPrice,
  'paidAmount': instance.paidAmount,
  'remainingAmount': instance.remainingAmount,
  'status': instance.status,
  'notes': instance.notes,
  'bookingStatus': _$BookingStatusEnumMap[instance.bookingStatus],
  'createdByUserName': instance.createdByUserName,
  'createdAt': instance.createdAt?.toIso8601String(),
};

const _$BookingStatusEnumMap = {
  BookingStatus.booked: 0,
  BookingStatus.partiallyPaid: 1,
  BookingStatus.paid: 2,
  BookingStatus.cancelled: 3,
};

BookingRequest _$BookingRequestFromJson(Map<String, dynamic> json) =>
    BookingRequest(
      customerName: json['customerName'] as String,
      contactNumber: json['contactNumber'] as String,
      bookingDate: DateTime.parse(json['bookingDate'] as String),
      dayName: json['dayName'] as String,
      bookingType: json['bookingType'] as String,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num).toDouble(),
      status: json['status'] as String,
      bookingStatus: $enumDecode(_$BookingStatusEnumMap, json['bookingStatus']),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$BookingRequestToJson(BookingRequest instance) =>
    <String, dynamic>{
      'customerName': instance.customerName,
      'contactNumber': instance.contactNumber,
      'bookingDate': instance.bookingDate.toIso8601String(),
      'dayName': instance.dayName,
      'bookingType': instance.bookingType,
      'totalPrice': instance.totalPrice,
      'paidAmount': instance.paidAmount,
      'status': instance.status,
      'bookingStatus': _$BookingStatusEnumMap[instance.bookingStatus]!,
      'notes': instance.notes,
    };
