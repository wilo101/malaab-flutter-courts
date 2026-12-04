import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../availability.dart';
import '../l10n.dart';
import '../models.dart';
import '../payment.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'payment_status.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.venue,
    required this.start,
    required this.hours,
  });
  final Venue venue;
  final DateTime start;
  final int hours;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _pay() async {
    final s = S.of(context);
    final state = context.read<AppState>();
    final gateway = context.read<PaymentGateway>();
    final nav = Navigator.of(context);
    final v = widget.venue;
    final total = totalMinorFor(v, widget.hours);
    final deposit = depositMinorFor(total);
    final id = 'bk${DateTime.now().microsecondsSinceEpoch}';

    setState(() {
      _busy = true;
      _error = null;
    });
    await state.add(
      Booking(
        id: id,
        venueId: v.id,
        start: widget.start,
        hours: widget.hours,
        totalMinor: total,
        depositMinor: deposit,
        status: BookingStatus.pending,
        paymentMode: gateway.mode,
        createdAt: DateTime.now(),
      ),
    );
    try {
      final session = await gateway.start(
        amountMinor: deposit,
        idempotencyKey: id,
        customerName: 'Malaab guest',
      );
      await state.update(id, paymentId: session.id);
      if (session.url != null && session.result == PaymentResult.initiated) {
        try {
          await launchUrl(session.url!, mode: LaunchMode.externalApplication);
        } catch (_) {
          // The status screen still lets the user retry or cancel.
        }
      }
      if (!mounted) return;
      await nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PaymentStatusScreen(
            bookingId: id,
            paymentId: session.id,
            initial: session.result,
            checkoutUrl: session.url,
          ),
        ),
      );
    } on PaymentException catch (e) {
      await state.update(id, status: BookingStatus.failed);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message == 'network' || e.message == 'timeout'
            ? s.t('networkError')
            : e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final gateway = context.read<PaymentGateway>();
    final v = widget.venue;
    final total = totalMinorFor(v, widget.hours);
    final deposit = depositMinorFor(total);
    final end = widget.start.add(Duration(hours: widget.hours));

    Widget row(String k, String val, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(color: kInk.withValues(alpha: 0.7)),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                fontSize: bold ? 17 : 15,
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('checkout'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            s.t('summary'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  row(s.t('venue'), s.venueName(v)),
                  row(
                    s.t('when'),
                    '${s.longDay(widget.start)}\n${s.range(widget.start, end)}',
                  ),
                  const Divider(height: 24),
                  row(s.t('total'), s.money(total)),
                  row(s.t('deposit'), s.money(deposit), bold: true),
                  row(s.t('balance'), s.money(total - deposit)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          gateway.isSandbox
              ? InfoBanner(title: s.t('sandboxTitle'), body: s.t('sandboxBody'))
              : InfoBanner(title: s.t('localTitle'), body: s.t('localBody')),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                color: Color(0xFFB3261E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _pay,
            child: _busy
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(s.t('startingPayment')),
                    ],
                  )
                : Text(s.t('payDeposit', {'price': s.money(deposit)})),
          ),
        ],
      ),
    );
  }
}
