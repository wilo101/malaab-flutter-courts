import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'models.dart';

const supportedLocales = [Locale('ar'), Locale('en')];

const _en = <String, String>{
  'appName': 'Malaab',
  'tagline': 'Book a court in a few taps',
  'search': 'Search venues or areas',
  'all': 'All',
  'padel': 'Padel',
  'football': 'Football',
  'perHour': '{price} / hour',
  'courtsCount': '{n} courts',
  'noResults': 'No venues match your search.',
  'amenities': 'Amenities',
  'pickDay': 'Pick a day',
  'pickSlot': 'Pick a time',
  'slotTaken': 'Booked',
  'slotMine': 'Yours',
  'slotsHelp': 'Each slot is one hour. Availability is sample data.',
  'hoursLabel': 'Duration',
  'hoursValue': '{n} h',
  'continueBtn': 'Continue',
  'selectSlotFirst': 'Choose a time to continue',
  'checkout': 'Checkout',
  'summary': 'Booking summary',
  'venue': 'Venue',
  'when': 'When',
  'total': 'Court total',
  'deposit': 'Deposit due now (30%)',
  'balance': 'Balance paid at the venue',
  'payDeposit': 'Pay deposit {price}',
  'sandboxTitle': 'Sandbox test payment',
  'sandboxBody': 'This is a test payment. No real money moves. Use Tap test card details on the payment page.',
  'localTitle': 'Local test mode',
  'localBody': 'No payment server is configured, so nothing is charged. The booking is confirmed locally for testing.',
  'processing': 'Waiting for payment',
  'processingBody': 'Finish the payment in the browser, then come back. We check the result automatically.',
  'checkNow': 'I have paid, check now',
  'cancelPayment': 'Cancel and release the slot',
  'startingPayment': 'Starting payment...',
  'paid': 'Deposit received',
  'confirmedTitle': 'Booking confirmed',
  'confirmedBody': 'Your court is reserved. Show this booking at the venue.',
  'failedTitle': 'Payment did not go through',
  'failedBody': 'The slot was released. You can try again.',
  'declined': 'The payment was declined.',
  'cancelled': 'The payment was cancelled.',
  'timedOut': 'The payment timed out.',
  'networkError': 'Could not reach the payment server. Check your connection and try again.',
  'tryAgain': 'Try again',
  'done': 'Done',
  'myBookings': 'My bookings',
  'noBookings': 'No bookings yet. Pick a venue and reserve a slot.',
  'upcoming': 'Upcoming',
  'past': 'Past',
  'cancelBooking': 'Cancel booking',
  'cancelConfirmTitle': 'Cancel this booking?',
  'cancelConfirmBody': 'The slot is released. Deposit refunds are not part of this demo; the venue would handle them.',
  'keep': 'Keep it',
  'yesCancel': 'Yes, cancel',
  'statusPending': 'Awaiting payment',
  'statusConfirmed': 'Confirmed',
  'statusFailed': 'Payment failed',
  'statusCancelled': 'Cancelled',
  'explore': 'Explore',
  'settings': 'Settings',
  'language': 'Language',
  'arabic': 'العربية',
  'english': 'English',
  'about': 'About this app',
  'aboutBody': 'A portfolio app by Abdelrahman Walaa. Venues, prices and availability are sample data. Payments run in Tap sandbox (test) mode only, and no real money moves.',
  'version': 'Version {v}',
  'currency': 'EGP',
  'slotAt': '{time}',
  'rating': 'Rating {r}',
  'back': 'Back',
  'favoriteHint': 'Open venue',
  'amenity_parking': 'Parking',
  'amenity_lights': 'Floodlights',
  'amenity_showers': 'Showers',
  'amenity_cafe': 'Cafe',
  'amenity_rental': 'Gear rental',
  'amenity_indoor': 'Indoor',
};

const _ar = <String, String>{
  'appName': 'ملعب',
  'tagline': 'احجز ملعبك في ثواني',
  'search': 'ابحث عن ملعب أو منطقة',
  'all': 'الكل',
  'padel': 'بادل',
  'football': 'كرة قدم',
  'perHour': '{price} / الساعة',
  'courtsCount': '{n} ملاعب',
  'noResults': 'مفيش ملاعب مطابقة للبحث.',
  'amenities': 'المرافق',
  'pickDay': 'اختر اليوم',
  'pickSlot': 'اختر الموعد',
  'slotTaken': 'محجوز',
  'slotMine': 'حجزك',
  'slotsHelp': 'مدة كل موعد ساعة. المواعيد المتاحة بيانات تجريبية.',
  'hoursLabel': 'المدة',
  'hoursValue': '{n} ساعة',
  'continueBtn': 'متابعة',
  'selectSlotFirst': 'اختر موعدًا للمتابعة',
  'checkout': 'إتمام الحجز',
  'summary': 'ملخص الحجز',
  'venue': 'الملعب',
  'when': 'الموعد',
  'total': 'إجمالي الملعب',
  'deposit': 'العربون المطلوب الآن (30%)',
  'balance': 'الباقي يُدفع في الملعب',
  'payDeposit': 'ادفع العربون {price}',
  'sandboxTitle': 'دفع تجريبي (Sandbox)',
  'sandboxBody': 'هذا دفع تجريبي. لا يتم سحب أي أموال حقيقية. استخدم بيانات بطاقة Tap التجريبية في صفحة الدفع.',
  'localTitle': 'وضع الاختبار المحلي',
  'localBody': 'لا يوجد خادم دفع مضبوط، لذلك لن يتم خصم أي مبلغ. يتم تأكيد الحجز محليًا لأغراض الاختبار.',
  'processing': 'بانتظار الدفع',
  'processingBody':
      'أكمل الدفع في المتصفح ثم ارجع هنا. بنتحقق من النتيجة تلقائيًا.',
  'checkNow': 'دفعت، تحقق الآن',
  'cancelPayment': 'إلغاء وتحرير الموعد',
  'startingPayment': 'جارٍ بدء الدفع...',
  'paid': 'تم استلام العربون',
  'confirmedTitle': 'تم تأكيد الحجز',
  'confirmedBody': 'تم حجز ملعبك. اعرض هذا الحجز في الملعب.',
  'failedTitle': 'لم تتم عملية الدفع',
  'failedBody': 'تم تحرير الموعد. تقدر تحاول مرة تانية.',
  'declined': 'تم رفض عملية الدفع.',
  'cancelled': 'تم إلغاء عملية الدفع.',
  'timedOut': 'انتهت مهلة الدفع.',
  'networkError': 'تعذر الوصول إلى خادم الدفع. تحقق من الاتصال وحاول مرة أخرى.',
  'tryAgain': 'حاول مرة أخرى',
  'done': 'تم',
  'myBookings': 'حجوزاتي',
  'noBookings': 'مفيش حجوزات لسه. اختر ملعب واحجز موعد.',
  'upcoming': 'القادمة',
  'past': 'السابقة',
  'cancelBooking': 'إلغاء الحجز',
  'cancelConfirmTitle': 'إلغاء هذا الحجز؟',
  'cancelConfirmBody': 'سيتم تحرير الموعد. استرداد العربون ليس جزءًا من هذا العرض التجريبي، والملعب هو من يتولاه.',
  'keep': 'أبقِ الحجز',
  'yesCancel': 'نعم، إلغاء',
  'statusPending': 'بانتظار الدفع',
  'statusConfirmed': 'مؤكد',
  'statusFailed': 'فشل الدفع',
  'statusCancelled': 'ملغي',
  'explore': 'استكشف',
  'settings': 'الإعدادات',
  'language': 'اللغة',
  'arabic': 'العربية',
  'english': 'English',
  'about': 'عن التطبيق',
  'aboutBody': 'تطبيق ضمن أعمال عبد الرحمن ولاء. الملاعب والأسعار والمواعيد بيانات تجريبية. المدفوعات تعمل في وضع Tap التجريبي (Sandbox) فقط، ولا يتم سحب أي أموال حقيقية.',
  'version': 'الإصدار {v}',
  'currency': 'ج.م',
  'slotAt': '{time}',
  'rating': 'التقييم {r}',
  'back': 'رجوع',
  'favoriteHint': 'افتح الملعب',
  'amenity_parking': 'موقف سيارات',
  'amenity_lights': 'إضاءة',
  'amenity_showers': 'دش',
  'amenity_cafe': 'كافيه',
  'amenity_rental': 'تأجير معدات',
  'amenity_indoor': 'مغلق',
};

class S {
  S(this.locale);
  final Locale locale;

  bool get isAr => locale.languageCode == 'ar';
  String get code => isAr ? 'ar' : 'en';

  static S of(BuildContext context) =>
      Localizations.of<S>(context, S) ?? S(const Locale('en'));

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  String t(String key, [Map<String, String> args = const {}]) {
    var s = (isAr ? _ar : _en)[key] ?? _en[key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  /// Digits follow the language: Arabic-Indic in Arabic, Latin in English.
  String digits(Object n) {
    final s = n.toString();
    if (!isAr) return s;
    const ar = '٠١٢٣٤٥٦٧٨٩';
    return s.replaceAllMapped(RegExp(r'\d'), (m) => ar[int.parse(m[0]!)]);
  }

  /// [minor] is in piasters (1/100 pound).
  String money(int minor) {
    final pounds = minor / 100;
    final text = pounds == pounds.roundToDouble()
        ? NumberFormat.decimalPattern('en').format(pounds.round())
        : pounds.toStringAsFixed(2);
    return isAr ? '${digits(text)} ${t('currency')}' : '${t('currency')} $text';
  }

  String day(DateTime d) => DateFormat('EEE d MMM', code).format(d);
  String longDay(DateTime d) => DateFormat('EEEE d MMMM', code).format(d);
  String time(DateTime d) => DateFormat('h:mm a', code).format(d);
  String range(DateTime a, DateTime b) =>
      isAr ? '${time(a)} إلى ${time(b)}' : '${time(a)} - ${time(b)}';

  String venueName(Venue v) => isAr ? v.nameAr : v.name;
  String venueArea(Venue v) => isAr ? v.areaAr : v.area;
  String sportName(Sport s) => t(s.name);
  String amenity(Amenity a) => t('amenity_${a.name}');

  String statusLabel(BookingStatus s) => switch (s) {
    BookingStatus.pending => t('statusPending'),
    BookingStatus.confirmed => t('statusConfirmed'),
    BookingStatus.failed => t('statusFailed'),
    BookingStatus.cancelled => t('statusCancelled'),
  };
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();
  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ar' || locale.languageCode == 'en';
  @override
  Future<S> load(Locale locale) => Future.value(S(locale));
  @override
  bool shouldReload(covariant LocalizationsDelegate<S> old) => false;
}
