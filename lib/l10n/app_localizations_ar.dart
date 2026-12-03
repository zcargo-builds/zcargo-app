// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'زد كارجو';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة السر';

  @override
  String get signIn => 'دخول';

  @override
  String get logout => 'خروج';

  @override
  String get orders => 'الطلبات';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get tracking => 'تتبع الشحنة';

  @override
  String get wallet => 'المحفظة';

  @override
  String get profile => 'حسابي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noOrders => 'لا توجد طلبات بعد';

  @override
  String get status => 'الحالة';

  @override
  String get reference => 'المرجع';

  @override
  String get pickup => 'الاستلام';

  @override
  String get dropoff => 'التسليم';

  @override
  String get weight => 'الوزن (كجم)';

  @override
  String get lastUpdate => 'آخر تحديث';

  @override
  String get driverTrips => 'رحلاتي';

  @override
  String get dispatcherBoard => 'لوحة الحركة';

  @override
  String get adminDashboard => 'لوحة التحكم';

  @override
  String get errorGeneric => 'حدث خطأ، جرّب تاني';

  @override
  String get sessionExpired => 'انتهت الجلسة، سجّل الدخول من جديد';

  @override
  String get permissions => 'الصلاحيات';

  @override
  String get role => 'الدور';

  @override
  String get company => 'الشركة';

  @override
  String get notConfigured => 'لم يتم ضبط إعدادات الاتصال بالخادم';

  @override
  String get live => 'مباشر';

  @override
  String get noPosition => 'لا يوجد موقع بعد';
}
