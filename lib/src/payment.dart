import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Where the payment server lives. Pass `--dart-define=PAYMENT_API_URL=https://...`.
/// Empty means local test mode: nothing is charged.
const paymentApiUrl = String.fromEnvironment('PAYMENT_API_URL');

enum PaymentResult {
  initiated,
  captured,
  declined,
  cancelled,
  timedOut,
  failed,
}

class PaymentException implements Exception {
  PaymentException(this.message);
  final String message;
  @override
  String toString() => 'PaymentException: $message';
}

class PaymentSession {
  const PaymentSession({required this.id, required this.result, this.url});
  final String id;
  final PaymentResult result;

  /// Hosted checkout page to open. Null when there is nothing to open.
  final Uri? url;
}

abstract class PaymentGateway {
  /// `tap-sandbox` or `local-test`, stored on each booking.
  String get mode;
  bool get isSandbox;

  Future<PaymentSession> start({
    required int amountMinor,
    required String idempotencyKey,
    required String customerName,
  });

  Future<PaymentResult> check(String paymentId);

  factory PaymentGateway.fromEnvironment() => paymentApiUrl.isEmpty
      ? LocalGateway()
      : TapGateway(baseUrl: paymentApiUrl);
}

/// Makes no charge. Used when no payment server is configured.
class LocalGateway implements PaymentGateway {
  LocalGateway({this.delay = const Duration(milliseconds: 600)});
  final Duration delay;

  @override
  String get mode => 'local-test';
  @override
  bool get isSandbox => false;

  @override
  Future<PaymentSession> start({
    required int amountMinor,
    required String idempotencyKey,
    required String customerName,
  }) async {
    await Future<void>.delayed(delay);
    return PaymentSession(
      id: 'local_$idempotencyKey',
      result: PaymentResult.captured,
    );
  }

  @override
  Future<PaymentResult> check(String paymentId) async => PaymentResult.captured;
}

/// Talks to the small Node server in `server/`. The server holds the Tap
/// secret key. The app never sees it, and card details are typed on Tap's own
/// hosted page, never in this app.
class TapGateway implements PaymentGateway {
  TapGateway({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  @override
  String get mode => 'tap-sandbox';
  @override
  bool get isSandbox => true;

  Uri _u(String path) =>
      Uri.parse(baseUrl.replaceAll(RegExp(r'/+$'), '') + path);

  static PaymentResult mapStatus(String? s) => switch (s) {
    'CAPTURED' => PaymentResult.captured,
    'DECLINED' || 'RESTRICTED' || 'FAILED' || 'VOID' => PaymentResult.declined,
    'CANCELLED' || 'ABANDONED' => PaymentResult.cancelled,
    'TIMEDOUT' => PaymentResult.timedOut,
    'INITIATED' || 'IN_PROGRESS' || 'AUTHORIZED' => PaymentResult.initiated,
    _ => PaymentResult.failed,
  };

  Future<Map<String, dynamic>> _json(Future<http.Response> req) async {
    final http.Response res;
    try {
      res = await req.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw PaymentException('timeout');
    } catch (_) {
      throw PaymentException('network');
    }
    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      // Non-JSON error body.
    }
    if (res.statusCode != 200) {
      throw PaymentException(
        (body['error'] as String?) ?? 'http_${res.statusCode}',
      );
    }
    return body;
  }

  @override
  Future<PaymentSession> start({
    required int amountMinor,
    required String idempotencyKey,
    required String customerName,
  }) async {
    final j = await _json(
      _client.post(
        _u('/charges'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amountMinor': amountMinor,
          'currency': 'EGP',
          'idempotencyKey': idempotencyKey,
          'customerName': customerName,
        }),
      ),
    );
    final id = j['id'] as String?;
    if (id == null) throw PaymentException('bad_response');
    final url = j['url'] as String?;
    return PaymentSession(
      id: id,
      result: mapStatus(j['status'] as String?),
      url: url == null ? null : Uri.tryParse(url),
    );
  }

  @override
  Future<PaymentResult> check(String paymentId) async {
    final j = await _json(_client.get(_u('/charges/$paymentId')));
    return mapStatus(j['status'] as String?);
  }
}
