/// نصوص مكتب العمليات. في ملف خاص بالفرع حتى لا تتصادم مفاتيح
/// `lib/l10n/app_ar.arb` مع بقية الشاشات التي تُبنى في نفس الوقت.
class AdminStrings {
  const AdminStrings._();

  static const String dashboard = 'لوحة العمليات';
  static const String accessDenied = 'مكتب العمليات مقصور على أدمن المنصة';
  static const String accessDeniedHint =
      'الدور يأتي من الخادم مع التوكين، ولا يوجد تبديل محلي. راجع مالك الحساب لو كان دورك يجب أن يكون أدمن.';
  static const String orders = 'الطلبات';
  static const String fleet = 'الأسطول';
  static const String customers = 'العملاء';
  static const String money = 'النقدية';
  static const String refresh = 'تحديث';

  static const String todayRevenue = 'إيراد اليوم';
  static const String todayVolume = 'حجم اليوم';
  static const String lastSevenDays = 'حجم آخر ٧ أيام';
  static const String codTitle = 'النقدية عند الاستلام';
  static const String needsAttention = 'يحتاج انتباه';
  static const String quickTools = 'أدوات سريعة';
  static const String systemState = 'حالة النظام';

  static const String ordersLabel = 'طلب';
  static const String tripsLabel = 'رحلة';
  static const String completedLabel = 'مكتملة';
  static const String commissionLabel = 'عمولة';
  static const String pendingPayoutsLabel = 'تعويضات';
  static const String owedToShippers = 'مستحق للشاحنين';
  static const String driverShortages = 'نقص عند السائقين';
  static const String awaitingSettlement = 'ينتظر التسوية';
  static const String ledgerBalanced = 'الدفتر متوازن';
  static const String ledgerImbalance = 'الدفتر غير متوازن';

  static const String searchHint = 'ابحث برقم الطلب، اللوحة، السائق أو المسار';
  static const String all = 'الكل';
  static const String scheduled = 'مجدول';
  static const String assigned = 'معيّن';
  static const String inTransit = 'في الطريق';
  static const String delivered = 'مسلَّم';
  static const String cancelled = 'ملغي';
  static const String newest = 'الأحدث';
  static const String highestValue = 'الأعلى قيمة';
  static const String visibleOrders = 'ظاهر';
  static const String visibleValue = 'قيمة الظاهر';
  static const String unassigned = 'بلا تعيين';
  static const String noOrders = 'لا توجد طلبات بهذه التصفية';
  static const String noOrdersHint = 'غيّر الحالة أو امسح البحث';
  static const String assign = 'تعيين';
  static const String changeStatus = 'تغيير الحالة';
  static const String details = 'التفاصيل';
  static const String noTrip = 'لا توجد رحلة لهذا الطلب بعد، فلا يمكن التعيين ولا تغيير الحالة';
  static const String assignTitle = 'تعيين شاحنة وسائق';
  static const String truck = 'الشاحنة';
  static const String driver = 'السائق';
  static const String confirmAssign = 'تأكيد التعيين';
  static const String overrideTitle = 'تغيير حالة الرحلة';
  static const String reason = 'سبب التغيير (٣ أحرف على الأقل)';
  static const String reasonRequired = 'اكتب سببًا واضحًا قبل التنفيذ';
  static const String apply = 'تنفيذ';
  static const String done = 'تم';

  static const String trucks = 'الشاحنات';
  static const String drivers = 'السائقون';
  static const String truckClasses = 'فئات الشاحنات';
  static const String documents = 'المستندات';
  static const String utilisation = 'التشغيل';
  static const String revenue = 'الإيراد';
  static const String onTime = 'الالتزام بالموعد';
  static const String earnings = 'المستحقات';
  static const String rating = 'التقييم';
  static const String suspend = 'إيقاف';
  static const String activate = 'تفعيل';
  static const String noFleet = 'لا توجد شاحنات في الأسطول';
  static const String noDrivers = 'لا يوجد سائقون';
  static const String noTypes = 'لا توجد فئات شاحنات';
  static const String baseFare = 'أجرة أساسية';
  static const String perKm = 'لكل كيلومتر';
  static const String perTonOverFirst = 'لكل طن زائد';
  static const String coolingFee = 'رسوم تبريد';
  static const String capacity = 'السعة';
  static const String refrigerated = 'مبرد';
  static const String noPricing = 'لا توجد قاعدة تسعير لهذه الفئة';

  static const String totalReceivable = 'إجمالي المستحقات';
  static const String overLimit = 'متجاوز الحد';
  static const String creditLimit = 'حد الائتمان';
  static const String receivable = 'المستحق';
  static const String noCustomers = 'لا توجد حسابات عملاء';
  static const String ownerCompany = 'شركة';
  static const String ownerClient = 'عميل';
  static const String ownerDriver = 'سائق';
  static const String ownerPlatform = 'المنصة';

  static const String expected = 'المتوقع';
  static const String collected = 'المحصّل';
  static const String net = 'الصافي';
  static const String settle = 'تسوية';
  static const String shortfall = 'نقص نقدية';
  static const String noCollections = 'لا توجد تحصيلات';
  static const String settleConfirm = 'تسوية هذا التحصيل إلى محفظة الشاحن؟';
  static const String cancel = 'إلغاء';
  static const String pending = 'قيد التحصيل';
  static const String settled = 'مسوّى';
  static const String shortStatus = 'نقص';
  static const String collectedStatus = 'محصَّل';
  static const String statusLabel = 'الحالة';
  static const String company = 'الشركة';
  static const String distance = 'المسافة';
  static const String weight = 'الوزن';
  static const String amount = 'المبلغ';
  static const String plate = 'اللوحة';
  static const String truckClass = 'الفئة';
}
