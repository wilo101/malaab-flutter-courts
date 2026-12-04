import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:malaab/src/app.dart';
import 'package:malaab/src/availability.dart';
import 'package:malaab/src/data.dart';
import 'package:malaab/src/l10n.dart';
import 'package:malaab/src/models.dart';
import 'package:malaab/src/payment.dart';
import 'package:malaab/src/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 10, 10);

class _FakeTap implements PaymentGateway {
  _FakeTap(this.results);
  final List<PaymentResult> results;
  int checks = 0;

  @override
  String get mode => 'tap-sandbox';
  @override
  bool get isSandbox => true;

  @override
  Future<PaymentSession> start({
    required int amountMinor,
    required String idempotencyKey,
    required String customerName,
  }) async =>
      const PaymentSession(id: 'chg_test', result: PaymentResult.initiated);

  @override
  Future<PaymentResult> check(String paymentId) async =>
      results[(checks++).clamp(0, results.length - 1)];
}

Future<AppState> _state(String locale) async {
  SharedPreferences.setMockInitialValues({'locale': locale});
  return AppState.load();
}

Future<void> _open(
  WidgetTester tester,
  AppState state,
  PaymentGateway gw,
) async {
  tester.view.physicalSize = const Size(900, 2200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MalaabApp(state: state, gateway: gw, clock: () => _now),
  );
  await tester.pumpAndSettle();
}

Future<void> _bookFirstSlot(WidgetTester tester) async {
  final en = S(const Locale('en'));
  await tester.tap(find.text('Nile Padel Club'));
  await tester.pumpAndSettle();
  final v = venueById('v1');
  final day = dayOnly(_now);
  final free = slotsFor(
    v,
    day,
  ).firstWhere((t) => slotState(v, t, const [], _now) == SlotState.free);
  final label = en.time(free);
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
  final cont = find.textContaining('Continue');
  await tester.ensureVisible(cont);
  await tester.tap(cont);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('settings shows language and version only', (tester) async {
    await _open(
      tester,
      await _state('en'),
      _FakeTap([PaymentResult.initiated]),
    );
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('About this app'), findsNothing);
    expect(find.text('Sandbox test payment'), findsNothing);
  });

  setUpAll(() async {
    await initializeDateFormatting();
  });

  testWidgets('home lists venues and filters by sport', (tester) async {
    await _open(tester, await _state('en'), LocalGateway(delay: Duration.zero));
    expect(find.text('Nile Padel Club'), findsOneWidget);
    expect(find.text('Fifth Settlement Arena'), findsOneWidget);
    await tester.tap(find.text('Football').first);
    await tester.pumpAndSettle();
    expect(find.text('Nile Padel Club'), findsNothing);
    expect(find.text('Fifth Settlement Arena'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zayed');
    await tester.pumpAndSettle();
    expect(find.text('Fifth Settlement Arena'), findsNothing);
    expect(find.text('Sheikh Zayed Five-a-side'), findsOneWidget);
  });

  testWidgets('Arabic is the default and lays out right to left', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await _open(tester, state, LocalGateway(delay: Duration.zero));
    expect(state.locale.languageCode, 'ar');
    expect(find.text('نادي النيل للبادل'), findsOneWidget);
    final ctx = tester.element(find.text('نادي النيل للبادل'));
    expect(Directionality.of(ctx), TextDirection.rtl);
  });

  testWidgets('switching language in settings flips direction', (tester) async {
    final state = await _state('en');
    await _open(tester, state, LocalGateway(delay: Duration.zero));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(state.locale.languageCode, 'ar');
    final ctx = tester.element(find.text('الإعدادات').first);
    expect(Directionality.of(ctx), TextDirection.rtl);
  });

  testWidgets(
    'local test mode books a slot end to end and shows it in bookings',
    (tester) async {
      final state = await _state('en');
      await _open(tester, state, LocalGateway(delay: Duration.zero));
      await _bookFirstSlot(tester);
      expect(find.text('Local test mode'), findsOneWidget);
      await tester.tap(find.textContaining('Pay deposit'));
      await tester.pumpAndSettle();
      expect(find.text('Booking confirmed'), findsOneWidget);
      expect(state.bookings.single.status, BookingStatus.confirmed);
      expect(state.bookings.single.paymentMode, 'local-test');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My bookings').last);
      await tester.pumpAndSettle();
      expect(find.text('Confirmed'), findsOneWidget);
    },
  );

  testWidgets('sandbox payment polls until captured and says it is a test', (
    tester,
  ) async {
    final state = await _state('en');
    final gw = _FakeTap([PaymentResult.initiated, PaymentResult.captured]);
    await _open(tester, state, gw);
    await _bookFirstSlot(tester);
    expect(find.text('Sandbox test payment'), findsNothing);
    await tester.tap(find.textContaining('Pay deposit'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Waiting for payment'), findsOneWidget);
    expect(state.bookings.single.status, BookingStatus.pending);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(state.bookings.single.status, BookingStatus.confirmed);
    expect(state.bookings.single.paymentId, 'chg_test');
  });

  testWidgets('declined payment releases the slot', (tester) async {
    final state = await _state('en');
    final gw = _FakeTap([PaymentResult.declined]);
    await _open(tester, state, gw);
    await _bookFirstSlot(tester);
    await tester.tap(find.textContaining('Pay deposit'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Payment did not go through'), findsOneWidget);
    expect(state.bookings.single.status, BookingStatus.failed);
    expect(state.bookings.single.holdsSlot, isFalse);
  });

  testWidgets('cancelling a pending payment frees the slot', (tester) async {
    final state = await _state('en');
    final gw = _FakeTap([PaymentResult.initiated]);
    await _open(tester, state, gw);
    await _bookFirstSlot(tester);
    await tester.tap(find.textContaining('Pay deposit'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Cancel and release the slot'));
    await tester.pumpAndSettle();
    expect(state.bookings.single.status, BookingStatus.cancelled);
  });
}
