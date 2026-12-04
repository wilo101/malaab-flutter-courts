import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../data.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = context.read<Clock>()();
    final all =
        context
            .watch<AppState>()
            .bookings
            .where((b) => b.status != BookingStatus.failed)
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final upcoming = all
        .where((b) => b.end.isAfter(now) && b.status != BookingStatus.cancelled)
        .toList();
    final rest = all
        .where((b) => !upcoming.contains(b))
        .toList()
        .reversed
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(
          s.t('myBookings'),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: kDeep,
          ),
        ),
        const SizedBox(height: 16),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 64,
                  color: kDeep.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 12),
                Text(
                  s.t('noBookings'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        if (upcoming.isNotEmpty) ...[
          Text(
            s.t('upcoming'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final b in upcoming) ...[
            _BookingCard(booking: b, canCancel: true),
            const SizedBox(height: 12),
          ],
        ],
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            s.t('past'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final b in rest) ...[
            _BookingCard(booking: b, canCancel: false),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.canCancel});
  final Booking booking;
  final bool canCancel;

  Future<void> _confirmCancel(BuildContext context) async {
    final s = S.of(context);
    final state = context.read<AppState>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('cancelConfirmTitle')),
        content: Text(s.t('cancelConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.t('keep')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.t('yesCancel')),
          ),
        ],
      ),
    );
    if (yes == true) {
      await state.update(booking.id, status: BookingStatus.cancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final v = venueById(booking.venueId);
    final (bg, fg) = switch (booking.status) {
      BookingStatus.confirmed => (kLime, kInk),
      BookingStatus.pending => (const Color(0xFFFFE9A6), kInk),
      _ => (const Color(0xFFE9ECE7), kInk),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sportIcon(v.sport), color: kDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.venueName(v),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    s.statusLabel(booking.status),
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${s.longDay(booking.start)}\n${s.range(booking.start, booking.end)}',
              style: const TextStyle(height: 1.45),
            ),
            const SizedBox(height: 6),
            Text(
              '${s.t('deposit')}: ${s.money(booking.depositMinor)}'
              '${booking.paymentMode == 'tap-sandbox' ? '  (${s.t('sandboxTitle')})' : ''}',
              style: TextStyle(
                fontSize: 13,
                color: kInk.withValues(alpha: 0.7),
              ),
            ),
            if (canCancel) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => _confirmCancel(context),
                  icon: const Icon(Icons.close, size: 18),
                  label: Text(s.t('cancelBooking')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
