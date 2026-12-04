enum Sport { padel, football }

class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.area,
    required this.areaAr,
    required this.sport,
    required this.pricePerHour,
    required this.openHour,
    required this.closeHour,
    required this.courts,
    required this.amenities,
    required this.rating,
    required this.photo,
  });

  final String id;
  final String name;
  final String nameAr;
  final String area;
  final String areaAr;
  final Sport sport;

  /// Whole Egyptian pounds per hour.
  final int pricePerHour;

  /// First slot starts at [openHour]; last slot ends at [closeHour] (24 means midnight).
  final int openHour;
  final int closeHour;
  final int courts;
  final List<Amenity> amenities;
  final double rating;

  /// Bundled photo asset. Illustrative only: see CREDITS.md.
  final String photo;
}

enum Amenity { parking, lights, showers, cafe, rental, indoor }

enum BookingStatus { pending, confirmed, failed, cancelled }

class Booking {
  Booking({
    required this.id,
    required this.venueId,
    required this.start,
    required this.hours,
    required this.totalMinor,
    required this.depositMinor,
    required this.status,
    required this.paymentMode,
    required this.createdAt,
    this.paymentId,
  });

  final String id;
  final String venueId;
  final DateTime start;
  final int hours;
  final int totalMinor;
  final int depositMinor;
  final BookingStatus status;

  /// `tap-sandbox` or `local-test`. Never a live payment.
  final String paymentMode;
  final DateTime createdAt;
  final String? paymentId;

  DateTime get end => start.add(Duration(hours: hours));

  /// A pending or confirmed booking blocks the slot.
  bool get holdsSlot =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  Booking copyWith({BookingStatus? status, String? paymentId}) => Booking(
    id: id,
    venueId: venueId,
    start: start,
    hours: hours,
    totalMinor: totalMinor,
    depositMinor: depositMinor,
    status: status ?? this.status,
    paymentMode: paymentMode,
    createdAt: createdAt,
    paymentId: paymentId ?? this.paymentId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'venueId': venueId,
    'start': start.toIso8601String(),
    'hours': hours,
    'totalMinor': totalMinor,
    'depositMinor': depositMinor,
    'status': status.name,
    'paymentMode': paymentMode,
    'createdAt': createdAt.toIso8601String(),
    'paymentId': paymentId,
  };

  static Booking fromJson(Map<String, dynamic> j) => Booking(
    id: j['id'] as String,
    venueId: j['venueId'] as String,
    start: DateTime.parse(j['start'] as String),
    hours: j['hours'] as int,
    totalMinor: j['totalMinor'] as int,
    depositMinor: j['depositMinor'] as int,
    status: BookingStatus.values.firstWhere(
      (s) => s.name == j['status'],
      orElse: () => BookingStatus.failed,
    ),
    paymentMode: j['paymentMode'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    paymentId: j['paymentId'] as String?,
  );
}
