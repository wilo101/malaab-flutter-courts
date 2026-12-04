// Renders the real screens with the bundled fonts into docs/screenshots.
// Skipped in normal runs. Regenerate with:
//   SCREENSHOTS=1 MATERIAL_ICONS=/path/to/MaterialIcons-Regular.otf flutter test test/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:malaab/src/app.dart';
import 'package:malaab/src/availability.dart';
import 'package:malaab/src/data.dart';
import 'package:malaab/src/payment.dart';
import 'package:malaab/src/state.dart';
import 'package:malaab/src/l10n.dart';
import 'package:malaab/src/models.dart';
import 'package:material_ui/material_ui.dart' show FilledButton, ListView;
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 10, 10);
final _on = Platform.environment['SCREENSHOTS'] == '1';
// Logical size and pixel ratio. Defaults give the README images. For stores:
// App Store 6.5in: W=428 H=926 R=3 (1284x2778). Google Play phone: W=360 H=640 R=3 (1080x1920).
final _w = double.parse(Platform.environment['SHOT_W'] ?? '390');
final _h = double.parse(Platform.environment['SHOT_H'] ?? '844');
final _r = double.parse(Platform.environment['SHOT_R'] ?? '2');
final _out = Platform.environment['SHOT_OUT'] ?? 'docs/screenshots';

class _SandboxFake implements PaymentGateway {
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
      const PaymentSession(id: 'chg_demo', result: PaymentResult.initiated);
  @override
  Future<PaymentResult> check(String paymentId) async =>
      PaymentResult.initiated;
}

Future<void> _font(String family, List<String> paths) async {
  final l = FontLoader(family);
  for (final p in paths) {
    final b = File(p).readAsBytesSync();
    l.addFont(Future.value(ByteData.view(Uint8List.fromList(b).buffer)));
  }
  await l.load();
}

final _key = GlobalKey();

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pump(const Duration(milliseconds: 300));
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_key));
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: _r));
  final data = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  Directory(_out).createSync(recursive: true);
  File('$_out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
}

Future<void> _pump(WidgetTester tester, AppState s, PaymentGateway g) async {
  tester.view.physicalSize = Size(_w, _h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _key,
      child: MalaabApp(state: s, gateway: g, clock: () => _now),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    if (!_on) return;
    await _font('Tajawal', [
      'assets/fonts/Tajawal-Regular.ttf',
      'assets/fonts/Tajawal-Medium.ttf',
      'assets/fonts/Tajawal-Bold.ttf',
    ]);
    await _font('MaterialIcons', [Platform.environment['MATERIAL_ICONS']!]);
  });

  // Warm up the image cache so the first rendered screen already has photos.
  testWidgets('warm up', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await _pump(tester, await AppState.load(), _SandboxFake());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pump();
  }, skip: !_on);

  for (final lang in ['ar', 'en']) {
    testWidgets('screens in $lang', (tester) async {
      SharedPreferences.setMockInitialValues({'locale': lang});
      final state = await AppState.load();
      await _pump(tester, state, _SandboxFake());
      await _shot(tester, '$lang-1-home');

      await tester.tap(
        find.text(lang == 'ar' ? 'نادي النيل للبادل' : 'Nile Padel Club'),
      );
      await tester.pumpAndSettle();
      final v = venueById('v1');
      final free = slotsFor(
        v,
        dayOnly(_now),
      ).firstWhere((t) => slotState(v, t, const [], _now) == SlotState.free);
      final label = S(Locale(lang)).time(free);
      await tester.drag(find.byType(ListView).first, const Offset(0, -330));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await _shot(tester, '$lang-2-venue-slots');

      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await _shot(tester, '$lang-3-checkout');

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      await _shot(tester, '$lang-4-waiting-for-payment');
    }, skip: !_on);
  }

  for (final lang in ['ar', 'en']) {
    testWidgets('bookings and settings in $lang', (tester) async {
      SharedPreferences.setMockInitialValues({'locale': lang});
      final state = await AppState.load();
      await state.add(
        Booking(
          id: 'bk1',
          venueId: 'v3',
          start: DateTime(2026, 12, 11, 20),
          hours: 1,
          totalMinor: 70000,
          depositMinor: 21000,
          status: BookingStatus.confirmed,
          paymentMode: 'tap-sandbox',
          createdAt: _now,
        ),
      );
      await _pump(tester, state, _SandboxFake());
      await tester.tap(find.text(lang == 'ar' ? 'حجوزاتي' : 'My bookings'));
      await tester.pumpAndSettle();
      await _shot(tester, '$lang-5-bookings');
      await tester.tap(find.text(lang == 'ar' ? 'الإعدادات' : 'Settings'));
      await tester.pumpAndSettle();
      await _shot(tester, '$lang-6-settings');
    }, skip: !_on);
  }
}
