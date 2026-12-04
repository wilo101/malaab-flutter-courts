import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:malaab/src/payment.dart';

void main() {
  test('status mapping covers Tap statuses', () {
    expect(TapGateway.mapStatus('CAPTURED'), PaymentResult.captured);
    expect(TapGateway.mapStatus('DECLINED'), PaymentResult.declined);
    expect(TapGateway.mapStatus('FAILED'), PaymentResult.declined);
    expect(TapGateway.mapStatus('CANCELLED'), PaymentResult.cancelled);
    expect(TapGateway.mapStatus('ABANDONED'), PaymentResult.cancelled);
    expect(TapGateway.mapStatus('TIMEDOUT'), PaymentResult.timedOut);
    expect(TapGateway.mapStatus('INITIATED'), PaymentResult.initiated);
    expect(TapGateway.mapStatus('SOMETHING_NEW'), PaymentResult.failed);
    expect(TapGateway.mapStatus(null), PaymentResult.failed);
  });

  test(
    'start posts the amount in EGP and parses the hosted page url',
    () async {
      late http.Request seen;
      final client = MockClient((req) async {
        seen = req;
        return http.Response(
          jsonEncode({
            'id': 'chg_1',
            'status': 'INITIATED',
            'url': 'https://tap.example/pay/1',
          }),
          200,
        );
      });
      final g = TapGateway(baseUrl: 'https://pay.example/', client: client);
      final s = await g.start(
        amountMinor: 12000,
        idempotencyKey: 'bk123',
        customerName: 'A',
      );
      expect(seen.url.toString(), 'https://pay.example/charges');
      final body = jsonDecode(seen.body) as Map<String, dynamic>;
      expect(body['amountMinor'], 12000);
      expect(body['currency'], 'EGP');
      expect(body['idempotencyKey'], 'bk123');
      expect(s.id, 'chg_1');
      expect(s.result, PaymentResult.initiated);
      expect(s.url, Uri.parse('https://tap.example/pay/1'));
      expect(g.mode, 'tap-sandbox');
      expect(g.isSandbox, isTrue);
    },
  );

  test('check reads the charge status', () async {
    final client = MockClient((req) async {
      expect(req.url.path, '/charges/chg_9');
      return http.Response(
        jsonEncode({'id': 'chg_9', 'status': 'CAPTURED'}),
        200,
      );
    });
    final g = TapGateway(baseUrl: 'https://pay.example', client: client);
    expect(await g.check('chg_9'), PaymentResult.captured);
  });

  test('server errors and network failures become PaymentException', () async {
    final bad = TapGateway(
      baseUrl: 'https://pay.example',
      client: MockClient(
        (_) async => http.Response(jsonEncode({'error': 'nope'}), 400),
      ),
    );
    await expectLater(
      bad.start(amountMinor: 12000, idempotencyKey: 'bk123', customerName: 'A'),
      throwsA(
        isA<PaymentException>().having((e) => e.message, 'message', 'nope'),
      ),
    );
    final down = TapGateway(
      baseUrl: 'https://pay.example',
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(
      down.check('chg_1'),
      throwsA(
        isA<PaymentException>().having((e) => e.message, 'message', 'network'),
      ),
    );
  });

  test('local gateway charges nothing and confirms', () async {
    final g = LocalGateway(delay: Duration.zero);
    final s = await g.start(
      amountMinor: 12000,
      idempotencyKey: 'bk1',
      customerName: 'A',
    );
    expect(s.result, PaymentResult.captured);
    expect(s.url, isNull);
    expect(g.isSandbox, isFalse);
    expect(g.mode, 'local-test');
  });
}
