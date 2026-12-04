import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../availability.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'checkout.dart';

class VenueScreen extends StatefulWidget {
  const VenueScreen({super.key, required this.venue});
  final Venue venue;

  @override
  State<VenueScreen> createState() => _VenueScreenState();
}

class _VenueScreenState extends State<VenueScreen> {
  late DateTime _day;
  DateTime? _slot;
  int _hours = 1;

  @override
  void initState() {
    super.initState();
    _day = dayOnly(context.read<Clock>()());
  }

  /// Hours that can be booked from [_slot] without running into a taken slot
  /// or the closing time.
  int _maxHours(Iterable<Booking> bookings, DateTime now) {
    final start = _slot;
    if (start == null) return 1;
    var n = 0;
    while (n < 3) {
      final t = start.add(Duration(hours: n));
      if (t.hour >= widget.venue.closeHour || t.day != start.day) break;
      if (slotState(widget.venue, t, bookings, now) != SlotState.free) break;
      n++;
    }
    return n < 1 ? 1 : n;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final v = widget.venue;
    final now = context.read<Clock>()();
    final bookings = context.watch<AppState>().bookings;
    final days = [
      for (var i = 0; i < 7; i++) dayOnly(now).add(Duration(days: i)),
    ];
    final slots = slotsFor(v, _day);
    final maxH = _maxHours(bookings, now);
    if (_hours > maxH) _hours = maxH;
    final total = totalMinorFor(v, _hours);

    return Scaffold(
      appBar: AppBar(title: Text(s.venueName(v))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          VenueArt(
            sport: v.sport,
            photo: v.photo,
            label: s.sportName(v.sport),
            height: 170,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  s.venueArea(v),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                size: 18,
                color: Color(0xFFE0A100),
              ),
              Text(s.digits(v.rating)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${s.t('perHour', {'price': s.money(v.pricePerHour * 100)})}  ·  ${s.t('courtsCount', {'n': s.digits(v.courts)})}',
            style: const TextStyle(fontWeight: FontWeight.w700, color: kDeep),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in v.amenities)
                Chip(
                  avatar: Icon(amenityIcon(a), size: 18),
                  label: Text(s.amenity(a)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            s.t('pickDay'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final d = days[i];
                final sel = d == _day;
                return Semantics(
                  button: true,
                  selected: sel,
                  label: s.longDay(d),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() {
                      _day = d;
                      _slot = null;
                      _hours = 1;
                    }),
                    child: Container(
                      width: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? kDeep : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: kDeep.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Text(
                        s.day(d).replaceFirst(' ', '\n'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: sel ? Colors.white : kInk,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.t('pickSlot'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            s.t('slotsHelp'),
            style: TextStyle(color: kInk.withValues(alpha: 0.65)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in slots) _slotChip(context, s, t, bookings, now),
            ],
          ),
          if (_slot != null && maxH > 1) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  s.t('hoursLabel'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (var h = 1; h <= maxH; h++)
                      ButtonSegment(
                        value: h,
                        label: Text(s.t('hoursValue', {'n': s.digits(h)})),
                      ),
                  ],
                  selected: {_hours},
                  onSelectionChanged: (x) => setState(() => _hours = x.first),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _slot == null
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CheckoutScreen(
                        venue: v,
                        start: _slot!,
                        hours: _hours,
                      ),
                    ),
                  ),
            child: Text(
              _slot == null
                  ? s.t('selectSlotFirst')
                  : '${s.t('continueBtn')}  ·  ${s.money(total)}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotChip(
    BuildContext context,
    S s,
    DateTime t,
    List<Booking> bookings,
    DateTime now,
  ) {
    final st = slotState(widget.venue, t, bookings, now);
    final selectable = st == SlotState.free;
    final sel = _slot != null && t.isAtSameMomentAs(_slot!);
    final label = s.time(t);
    final (bg, fg) = switch (st) {
      SlotState.free => sel ? (kDeep, Colors.white) : (Colors.white, kInk),
      SlotState.mine => (kLime.withValues(alpha: 0.5), kInk),
      _ => (const Color(0xFFE9ECE7), kInk.withValues(alpha: 0.4)),
    };
    return Semantics(
      button: selectable,
      selected: sel,
      label: st == SlotState.taken
          ? '$label, ${s.t('slotTaken')}'
          : st == SlotState.mine
          ? '$label, ${s.t('slotMine')}'
          : label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: selectable
            ? () => setState(() {
                _slot = t;
                _hours = 1;
              })
            : null,
        child: Container(
          constraints: const BoxConstraints(minWidth: 92, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: kDeep.withValues(alpha: selectable ? 0.2 : 0.05),
            ),
          ),
          child: Text(
            st == SlotState.taken
                ? '$label\n${s.t('slotTaken')}'
                : st == SlotState.mine
                ? '$label\n${s.t('slotMine')}'
                : label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w500,
              fontSize: st == SlotState.free || st == SlotState.past ? 15 : 13,
              decoration: st == SlotState.past
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
