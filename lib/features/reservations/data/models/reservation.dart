import 'package:equatable/equatable.dart';

class Reservation extends Equatable {
  final String id;
  final String customerId;
  final DateTime reservationDate;
  final String dayOfWeek;
  final String reservationType;
  final double totalPrice;
  final double paidAmount;
  final double remainingAmount;
  final String status;
  final String? notes;
  final String createdBy;
  final DateTime createdAt;

  const Reservation({
    required this.id,
    required this.customerId,
    required this.reservationDate,
    required this.dayOfWeek,
    required this.reservationType,
    required this.totalPrice,
    required this.paidAmount,
    required this.remainingAmount,
    required this.status,
    this.notes,
    required this.createdBy,
    required this.createdAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      customerId: json['customer_id'],
      reservationDate: DateTime.parse(json['reservation_date']),
      dayOfWeek: json['day_of_week'],
      reservationType: json['reservation_type'],
      totalPrice: (json['total_price'] as num).toDouble(),
      paidAmount: (json['paid_amount'] as num).toDouble(),
      remainingAmount: (json['remaining_amount'] as num).toDouble(),
      status: json['status'],
      notes: json['notes'],
      createdBy: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'reservation_date': reservationDate.toIso8601String().split('T')[0],
      'day_of_week': dayOfWeek,
      'reservation_type': reservationType,
      'total_price': totalPrice,
      'paid_amount': paidAmount,
      'remaining_amount': remainingAmount,
      'status': status,
      'notes': notes,
      'created_by': createdBy,
    };
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        reservationDate,
        dayOfWeek,
        reservationType,
        totalPrice,
        paidAmount,
        remainingAmount,
        status,
        notes,
        createdBy,
        createdAt,
      ];
}
