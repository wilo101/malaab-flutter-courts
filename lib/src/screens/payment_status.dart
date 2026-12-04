import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../l10n.dart';
import '../models.dart';
import '../payment.dart';
import '../state.dart';
import '../theme.dart';

/// Shows the outcome of a payment: waiting, confirmed, or failed. While a
/// hosted Tap page is open elsewhere it polls the charge until it settles.
class PaymentStatusScreen extends StatefulWidget {
  const PaymentStatusScreen({
    super.key,
    required this.bookingId,
    required this.paymentId,
    required this.initial,
    this.checkoutUrl,
    this.pollEvery = const Duration(seconds: 3),
    this.giveUpAfter = const Duration(minutes: 5),
  });

  final String bookingId;
  final String paymentId;
  final PaymentResult initial;
  final Uri? checkoutUrl;
  final Duration pollEvery;
  final Duration giveUpAfter;

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen>
    with WidgetsBindingObserver {
  PaymentResult _result = PaymentResult.initiated;
  bool _networkTrouble = false;
  bool _checking = false;
  Timer? _timer;
  late final Stopwatch _clock = Stopwatch()..start();

  bool get _settled => _result != PaymentResult.initiated;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _result = widget.initial;
    if (_settled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _apply(_result));
    } else {
      _timer = Timer.periodic(widget.pollEvery, (_) => _check());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_settled) _check();
  }

  Future<void> _apply(PaymentResult r) async {
    final app = context.read<AppState>();
    await app.update(
      widget.bookingId,
      status: r == PaymentResult.captured
          ? BookingStatus.confirmed
          : BookingStatus.failed,
    );
    if (!mounted) return;
    setState(() => _result = r);
    _timer?.cancel();
  }

  Future<void> _check() async {
    if (_checking || _settled) return;
    _checking = true;
    final gateway = context.read<PaymentGateway>();
    try {
      final r = await gateway.check(widget.paymentId);
      if (!mounted) return;
      setState(() => _networkTrouble = false);
      if (r != PaymentResult.initiated) {
        await _apply(r);
      } else if (_clock.elapsed > widget.giveUpAfter) {
        await _apply(PaymentResult.timedOut);
      }
    } on PaymentException {
      if (mounted) setState(() => _networkTrouble = true);
    } finally {
      _checking = false;
    }
  }

  Future<void> _cancel() async {
    final nav = Navigator.of(context);
    await context.read<AppState>().update(
      widget.bookingId,
      status: BookingStatus.cancelled,
    );
    nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final booking = context.watch<AppState>().bookingById(widget.bookingId);
    final ok = _result == PaymentResult.captured;
    final waiting = !_settled;

    final (IconData icon, Color color, String title, String body) = waiting
        ? (
            Icons.hourglass_top_rounded,
            kDeep,
            s.t('processing'),
            s.t('processingBody'),
          )
        : ok
        ? (
            Icons.check_circle_rounded,
            const Color(0xFF1B8A4B),
            s.t('confirmedTitle'),
            s.t('confirmedBody'),
          )
        : (
            Icons.error_rounded,
            const Color(0xFFB3261E),
            s.t('failedTitle'),
            '${switch (_result) {
              PaymentResult.cancelled => s.t('cancelled'),
              PaymentResult.timedOut => s.t('timedOut'),
              _ => s.t('declined'),
            }} ${s.t('failedBody')}',
          );

    return PopScope(
      canPop: _settled,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(s.t('checkout')),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(icon, size: 84, color: color),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.45),
              ),
              if (booking != null) ...[
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      '${s.venueName(venueById(booking.venueId))}\n${s.longDay(booking.start)}, ${s.range(booking.start, booking.end)}\n${s.t('deposit')}: ${s.money(booking.depositMinor)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ),
              ],
              if (waiting && _networkTrouble) ...[
                const SizedBox(height: 12),
                Text(
                  s.t('networkError'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFB3261E)),
                ),
              ],
              const Spacer(),
              if (waiting) ...[
                if (widget.checkoutUrl != null)
                  OutlinedButton(
                    onPressed: () => launchUrl(
                      widget.checkoutUrl!,
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text(s.t('tryAgain')),
                  ),
                if (widget.checkoutUrl != null) const SizedBox(height: 10),
                FilledButton(onPressed: _check, child: Text(s.t('checkNow'))),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _cancel,
                  child: Text(s.t('cancelPayment')),
                ),
              ] else
                FilledButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(s.t('done')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
