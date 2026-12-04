import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs, this._locale, this._bookings);

  final SharedPreferences _prefs;
  Locale _locale;
  final List<Booking> _bookings;

  static const _kLocale = 'locale';
  static const _kBookings = 'bookings';

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocale) ?? 'ar';
    final raw = prefs.getString(_kBookings);
    final list = <Booking>[];
    if (raw != null) {
      try {
        for (final j in jsonDecode(raw) as List<dynamic>) {
          list.add(Booking.fromJson(j as Map<String, dynamic>));
        }
      } catch (_) {
        // A corrupt store should not stop the app from opening.
      }
    }
    return AppState._(prefs, Locale(code), list);
  }

  Locale get locale => _locale;
  List<Booking> get bookings => List.unmodifiable(_bookings);

  Booking? bookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> setLocale(Locale l) async {
    _locale = l;
    await _prefs.setString(_kLocale, l.languageCode);
    notifyListeners();
  }

  Future<void> add(Booking b) async {
    _bookings.insert(0, b);
    await _save();
  }

  Future<void> update(
    String id, {
    BookingStatus? status,
    String? paymentId,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == id);
    if (i < 0) return;
    _bookings[i] = _bookings[i].copyWith(status: status, paymentId: paymentId);
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setString(
      _kBookings,
      jsonEncode(_bookings.map((b) => b.toJson()).toList()),
    );
    notifyListeners();
  }
}
