import 'models.dart';

/// Deposit is 30% of the total, rounded up to a whole pound, in piasters.
int depositMinorFor(int totalMinor) {
  final pounds = (totalMinor * 30 / 100 / 100).ceil();
  return pounds * 100;
}

int totalMinorFor(Venue v, int hours) => v.pricePerHour * 100 * hours;

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Start times (one hour each) a venue offers on [day].
List<DateTime> slotsFor(Venue v, DateTime day) {
  final d = dayOnly(day);
  return [
    for (var h = v.openHour; h < v.closeHour; h++)
      DateTime(d.year, d.month, d.day, h),
  ];
}

/// Deterministic sample availability: about a third of slots are "already
/// booked by others". This is demo data, not a real calendar.
bool takenBySample(Venue v, DateTime start) {
  final seed =
      v.id.codeUnits.fold<int>(7, (a, b) => a * 31 + b) +
      start.year * 373 +
      start.month * 97 +
      start.day * 31 +
      start.hour * 17;
  return seed % 3 == 0;
}

enum SlotState { free, taken, past, mine }

SlotState slotState(
  Venue v,
  DateTime start,
  Iterable<Booking> bookings,
  DateTime now,
) {
  if (!start.isAfter(now)) return SlotState.past;
  for (final b in bookings) {
    if (b.venueId == v.id && b.holdsSlot && b.start == start) {
      return SlotState.mine;
    }
  }
  if (takenBySample(v, start)) return SlotState.taken;
  return SlotState.free;
}
