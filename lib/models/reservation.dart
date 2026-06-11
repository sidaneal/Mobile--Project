class Reservation {
  Reservation({
    required this.id,
    required this.userId,
    required this.packageId,
    required this.eventDateTime,
    required this.numGuests,
    required this.serviceCharge,
    required this.totalPrice,
    required this.status,
  });

  final String id;
  final String userId;
  final String packageId;
  final DateTime eventDateTime;
  final int numGuests;
  final double serviceCharge;
  final double totalPrice;
  final String status;

  bool get isUpcoming {
    return eventDateTime.isAfter(
      DateTime.now(),
    ) &&
        status != 'cancelled';
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'package_id': packageId,
      'event_datetime':
      eventDateTime.toIso8601String(),
      'num_guests': numGuests,
      'service_charge': serviceCharge,
      'total_price': totalPrice,
      'status': status,
    };
  }

  factory Reservation.fromMap(
      Map<String, Object?> map,
      ) {
    return Reservation(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      packageId: map['package_id'] as String,
      eventDateTime: DateTime.parse(
        map['event_datetime'] as String,
      ),
      numGuests: map['num_guests'] as int,
      serviceCharge:
      (map['service_charge'] as num)
          .toDouble(),
      totalPrice:
      (map['total_price'] as num)
          .toDouble(),
      status: map['status'] as String,
    );
  }
}
