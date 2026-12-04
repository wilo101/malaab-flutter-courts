import 'package:flutter_test/flutter_test.dart';
import 'package:malaab/src/availability.dart';
import 'package:malaab/src/data.dart';
import 'package:malaab/src/models.dart';

void main() {
  test('deposit is 30% rounded up to a whole pound', () {
    expect(depositMinorFor(40000), 12000); // 400 EGP -> 120 EGP
    expect(depositMinorFor(35000), 10500); // 350 EGP -> 105 EGP
    expect(depositMinorFor(55000), 16500);
    expect(depositMinorFor(10001), 3100); // 100.01 EGP -> 30.003 -> 31 EGP
  });

  test('total is hourly price times hours, in piasters', () {
    expect(totalMinorFor(venueById('v1'), 2), 80000);
  });

  test('slots cover opening hours, one per hour', () {
    final v = venueById('v3'); // 16 to 24
    final slots = slotsFor(v, DateTime(2026, 12, 10, 13));
    expect(slots.length, 8);
    expect(slots.first, DateTime(2026, 12, 10, 16));
    expect(slots.last, DateTime(2026, 12, 10, 23));
  });

  test('sample availability is deterministic', () {
    final v = venueById('v1');
    final t = DateTime(2026, 12, 11, 18);
    expect(takenBySample(v, t), takenBySample(v, t));
  });

  test('slot states: past, mine, taken, free', () {
    final v = venueById('v1');
    final now = DateTime(2026, 12, 10, 12);
    expect(
      slotState(v, DateTime(2026, 12, 10, 9), const [], now),
      SlotState.past,
    );

    final day = DateTime(2026, 12, 12);
    final free = slotsFor(v, day).firstWhere((t) => !takenBySample(v, t));
    expect(slotState(v, free, const [], now), SlotState.free);

    Booking mk(BookingStatus st) => Booking(
      id: 'b',
      venueId: v.id,
      start: free,
      hours: 1,
      totalMinor: 40000,
      depositMinor: 12000,
      status: st,
      paymentMode: 'local-test',
      createdAt: now,
    );
    expect(
      slotState(v, free, [mk(BookingStatus.confirmed)], now),
      SlotState.mine,
    );
    expect(
      slotState(v, free, [mk(BookingStatus.pending)], now),
      SlotState.mine,
    );
    // Failed and cancelled bookings release the slot.
    expect(slotState(v, free, [mk(BookingStatus.failed)], now), SlotState.free);
    expect(
      slotState(v, free, [mk(BookingStatus.cancelled)], now),
      SlotState.free,
    );

    final taken = slotsFor(v, day).firstWhere(takenBySample.bind(v));
    expect(slotState(v, taken, const [], now), SlotState.taken);
  });

  test('booking survives a JSON round trip', () {
    final b = Booking(
      id: 'x',
      venueId: 'v2',
      start: DateTime(2026, 12, 20, 19),
      hours: 2,
      totalMinor: 100000,
      depositMinor: 30000,
      status: BookingStatus.confirmed,
      paymentMode: 'tap-sandbox',
      createdAt: DateTime(2026, 12, 4),
      paymentId: 'chg_1',
    );
    final c = Booking.fromJson(b.toJson());
    expect(c.start, b.start);
    expect(c.status, BookingStatus.confirmed);
    expect(c.paymentId, 'chg_1');
    expect(c.end, DateTime(2026, 12, 20, 21));
  });
}

extension on bool Function(Venue, DateTime) {
  bool Function(DateTime) bind(Venue v) =>
      (t) => this(v, t);
}
