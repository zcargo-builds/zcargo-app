import 'dart:typed_data';

import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/admin/data/admin_repository.dart';
import 'package:zcargo_app/features/admin/model/admin_account.dart';
import 'package:zcargo_app/features/admin/model/admin_order.dart';
import 'package:zcargo_app/features/admin/model/order_pii.dart';
import 'package:zcargo_app/features/admin/model/admin_summary.dart';
import 'package:zcargo_app/features/admin/model/cod_collection.dart';
import 'package:zcargo_app/features/admin/model/partner_application.dart';
import 'package:zcargo_app/features/admin/model/company_pricing.dart';
import 'package:zcargo_app/features/admin/model/document.dart';
import 'package:zcargo_app/features/admin/model/rbac.dart';
import 'package:zcargo_app/features/admin/model/support_ticket.dart';
import 'package:zcargo_app/features/admin/model/fleet.dart';
import 'package:zcargo_app/features/admin/model/intl_pricing.dart';
import 'package:zcargo_app/features/admin/model/broadcast.dart';

const IntlVehicle _trailer =
    IntlVehicle(code: 'trailer', nameAr: 'تريلا', maxWeightKg: 25000, maxVolumeM3: 90);

/// بيانات اختبار فقط — ليست في مسار التطبيق ولا تُحمَّل معه.
/// الشاشات في الإنتاج تقرأ من الـAPI وحده، وفراغ القاعدة يظهر كحالة فارغة مصمَّمة.
/// وجود هذا الملف تحت `test/` مقصود: لا بيانات وهمية داخل `lib/`.
class AdminDemoData {
  const AdminDemoData._();

  /// قائمة النقل الدولي كما تظهر للأدمن: السعر الأساسي بعملة السطر،
  /// ونطاق المجمد والجاف بفارق ٣–٥ ورقات (الورقة ١٠٠ من العملة).
  static List<IntlTariff> intlTariffs() => const <IntlTariff>[
        IntlTariff(id: 'l1', laneAr: 'جده / المدينة', amount: 22000, currency: 'SAR', noteValue: 100, frozenMin: 22300, frozenMax: 22500, dryMin: 21500, dryMax: 21700, egpAmount: 317009, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l2', laneAr: 'بريده / الرياض', amount: 23000, currency: 'SAR', noteValue: 100, frozenMin: 23300, frozenMax: 23500, dryMin: 22500, dryMax: 22700, egpAmount: 331418.5, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l3', laneAr: 'الدمام / خميس', amount: 23500, currency: 'SAR', noteValue: 100, frozenMin: 23800, frozenMax: 24000, dryMin: 23000, dryMax: 23200, egpAmount: 338623.25, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l4', laneAr: 'المملكة الاردنية', amount: 4500, currency: 'USD', noteValue: 100, frozenMin: 4800, frozenMax: 5000, dryMin: 4000, dryMax: 4200, egpAmount: 243328.95, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l5', laneAr: 'بين الحدين', amount: 7000, currency: 'USD', noteValue: 100, frozenMin: 7300, frozenMax: 7500, dryMin: 6500, dryMax: 6700, egpAmount: 378511.7, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l6', laneAr: 'سوريا نصيب', amount: 7000, currency: 'USD', noteValue: 100, frozenMin: 7300, frozenMax: 7500, dryMin: 6500, dryMax: 6700, egpAmount: 378511.7, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l7', laneAr: 'الكويت', amount: 7500, currency: 'USD', noteValue: 100, frozenMin: 7800, frozenMax: 8000, dryMin: 7000, dryMax: 7200, egpAmount: 405548.25, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l8', laneAr: 'البحرين', amount: 8500, currency: 'USD', noteValue: 100, frozenMin: 8800, frozenMax: 9000, dryMin: 8000, dryMax: 8200, egpAmount: 459621.35, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l9', laneAr: 'قطر', amount: 8500, currency: 'USD', noteValue: 100, frozenMin: 8800, frozenMax: 9000, dryMin: 8000, dryMax: 8200, egpAmount: 459621.35, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l10', laneAr: 'دبي', amount: 10000, currency: 'USD', noteValue: 100, frozenMin: 10300, frozenMax: 10500, dryMin: 9500, dryMax: 9700, egpAmount: 540731, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l11', laneAr: 'مسقط', amount: 10000, currency: 'USD', noteValue: 100, frozenMin: 10300, frozenMax: 10500, dryMin: 9500, dryMax: 9700, egpAmount: 540731, convertsToEgp: true, vehicle: _trailer),
        IntlTariff(id: 'l12', laneAr: 'ليبيا طرابلس', amount: 30000, currency: 'LYD', noteValue: 100, frozenMin: 30300, frozenMax: 30500, dryMin: 29500, dryMax: 29700, convertsToEgp: true, rateMissing: true, vehicle: _trailer),
      ];

  static final DateTime _today = DateTime(2026, 12, 3, 20, 0);

  static AdminSummary summary() => const AdminSummary(
        orders: 128,
        trips: 96,
        completedTrips: 74,
        revenue: 486300,
        commission: 58356,
        pendingPayouts: 4,
        pendingPayoutAmount: 48200,
        ledgerBalance: 0,
        cod: CodExposure(
          owedToShippers: 96400,
          driverShortages: 1850,
          awaitingSettlement: 41200,
        ),
        flags: [
          FeatureFlag(key: 'cod_enabled', enabled: true),
          FeatureFlag(key: 'return_legs', enabled: true),
          FeatureFlag(key: 'auto_dispatch', enabled: false),
        ],
      );

  static List<DailyPoint> daily() => [
        DailyPoint(day: _today.subtract(const Duration(days: 6)), orders: 14, tripsCompleted: 9, revenue: 41200, commission: 4944, onTime: 8, late: 1),
        DailyPoint(day: _today.subtract(const Duration(days: 5)), orders: 18, tripsCompleted: 12, revenue: 52750, commission: 6330, onTime: 11, late: 1),
        DailyPoint(day: _today.subtract(const Duration(days: 4)), orders: 11, tripsCompleted: 8, revenue: 33800, commission: 4056, onTime: 6, late: 2),
        DailyPoint(day: _today.subtract(const Duration(days: 3)), orders: 22, tripsCompleted: 16, revenue: 71400, commission: 8568, onTime: 14, late: 2),
        DailyPoint(day: _today.subtract(const Duration(days: 2)), orders: 19, tripsCompleted: 13, revenue: 60950, commission: 7314, onTime: 12, late: 1),
        DailyPoint(day: _today.subtract(const Duration(days: 1)), orders: 26, tripsCompleted: 18, revenue: 84200, commission: 10104, onTime: 16, late: 2),
        DailyPoint(day: _today, orders: 18, tripsCompleted: 11, revenue: 57300, commission: 6876, onTime: 10, late: 1),
      ];

  static List<AdminOrder> orders() => [
        AdminOrder(
          id: 'ord-7101',
          reference: 'NILE-4471',
          status: 'in_transit',
          pickupAddress: 'ميناء الإسكندرية، رصيف ٤',
          dropoffAddress: 'مدينة نصر، القاهرة',
          weightKg: 6400,
          distanceKm: 225,
          amount: 3775,
          truckClass: 'نقل 10 طن',
          plate: 'أ ب ج 1284',
          driverName: 'محمود فتحي',
          companyName: 'شركة النيل للشحن',
          createdAt: DateTime(2026, 12, 3, 7, 40),
          tripId: 'trip-9001',
        ),
        AdminOrder(
          id: 'ord-7102',
          reference: 'DELTA-2210',
          status: 'scheduled',
          pickupAddress: 'برج العرب، الإسكندرية',
          dropoffAddress: 'طنطا، الغربية',
          weightKg: 3200,
          distanceKm: 118,
          amount: 1840,
          truckClass: 'جامبو',
          companyName: 'الدلتا للخدمات اللوجستية',
          createdAt: DateTime(2026, 12, 3, 9, 5),
        ),
        AdminOrder(
          id: 'ord-7103',
          reference: 'CAI-8891',
          status: 'at_pickup',
          pickupAddress: 'العاشر من رمضان، الشرقية',
          dropoffAddress: '٦ أكتوبر، الجيزة',
          weightKg: 11200,
          distanceKm: 96,
          amount: 2460,
          truckClass: 'تريلا',
          plate: 'س ص ع 4471',
          driverName: 'سيد عبد الرحمن',
          companyName: 'شركة النيل للشحن',
          createdAt: DateTime(2026, 12, 2, 16, 20),
          tripId: 'trip-9002',
        ),
        AdminOrder(
          id: 'ord-7104',
          reference: 'SOKHNA-118',
          status: 'delivered',
          pickupAddress: 'السخنة، السويس',
          dropoffAddress: 'المعادي، القاهرة',
          weightKg: 1450,
          distanceKm: 142,
          amount: 1980,
          truckClass: 'ربع نقل',
          plate: 'م ن هـ 9032',
          driverName: 'كريم السيد',
          companyName: 'الدلتا للخدمات اللوجستية',
          createdAt: DateTime(2026, 12, 1, 11, 10),
          tripId: 'trip-9003',
        ),
        AdminOrder(
          id: 'ord-7105',
          reference: 'ALX-6620',
          status: 'assigned',
          pickupAddress: 'العجمي، الإسكندرية',
          dropoffAddress: 'دمنهور، البحيرة',
          weightKg: 5200,
          distanceKm: 78,
          amount: 1420,
          truckClass: 'نقل 5 طن',
          plate: 'ط ي ك 3310',
          driverName: 'أحمد سمير',
          companyName: 'شركة النيل للشحن',
          createdAt: DateTime(2026, 12, 3, 12, 30),
          tripId: 'trip-9004',
        ),
        AdminOrder(
          id: 'ord-7106',
          reference: 'GIZA-309',
          status: 'cancelled',
          pickupAddress: 'فيصل، الجيزة',
          dropoffAddress: 'المنصورة، الدقهلية',
          weightKg: 900,
          distanceKm: 168,
          amount: 1290,
          truckClass: 'ربع نقل',
          companyName: 'الدلتا للخدمات اللوجستية',
          createdAt: DateTime(2026, 12, 2, 8, 0),
        ),
      ];

  static List<TruckType> truckTypes() => const [
        TruckType(code: 'quarter', nameAr: 'ربع نقل', nameEn: 'Quarter truck', maxWeightKg: 1500, maxVolumeM3: 6, baseFare: 120, perKm: 7.5, perTonOverFirst: 25),
        TruckType(code: 'jumbo', nameAr: 'جامبو', nameEn: 'Jumbo', maxWeightKg: 4000, maxVolumeM3: 20, baseFare: 250, perKm: 9.5, perTonOverFirst: 40),
        TruckType(code: 'five_ton', nameAr: 'نقل ٥ طن', nameEn: '5 ton', maxWeightKg: 5000, maxVolumeM3: 24, baseFare: 320, perKm: 11, perTonOverFirst: 45),
        TruckType(code: 'ten_ton', nameAr: 'نقل ١٠ طن', nameEn: '10 ton', maxWeightKg: 10000, maxVolumeM3: 40, baseFare: 450, perKm: 13, perTonOverFirst: 55, coolingFee: 180),
        TruckType(code: 'trailer', nameAr: 'تريلا', nameEn: 'Trailer', maxWeightKg: 25000, maxVolumeM3: 80, baseFare: 700, perKm: 16, perTonOverFirst: 60),
      ];

  static List<FleetTruck> fleet() => const [
        FleetTruck(id: 't1', plate: 'أ ب ج 1284', trips: 42, completed: 38, utilisationPct: 78.4, revenue: 96400),
        FleetTruck(id: 't2', plate: 'س ص ع 4471', trips: 31, completed: 29, utilisationPct: 64.2, revenue: 81250),
        FleetTruck(id: 't3', plate: 'م ن هـ 9032', trips: 55, completed: 51, utilisationPct: 88.1, revenue: 63400),
        FleetTruck(id: 't4', plate: 'ط ي ك 3310', trips: 12, completed: 9, utilisationPct: 41.7, revenue: 21800),
      ];

  static List<DriverRow> drivers() => const [
        DriverRow(id: 'd1', name: 'محمود فتحي', trips: 42, completed: 38, onTimePct: 92.1, earnings: 18400, rating: 4.8, status: 'active'),
        DriverRow(id: 'd2', name: 'سيد عبد الرحمن', trips: 31, completed: 29, onTimePct: 86.2, earnings: 14200, rating: 4.5, status: 'active'),
        DriverRow(id: 'd3', name: 'كريم السيد', trips: 55, completed: 51, onTimePct: 94.4, earnings: 22100, rating: 4.9, status: 'active'),
        DriverRow(id: 'd4', name: 'أحمد سمير', trips: 12, completed: 9, onTimePct: 71.0, earnings: 6100, rating: 3.9, status: 'suspended'),
      ];

  static List<AdminAccount> accounts() => const [
        AdminAccount(id: 'a1', name: 'شركة النيل للشحن', ownerType: 'company', code: 'NILE', creditLimit: 50000, receivable: 32400, status: 'active'),
        AdminAccount(id: 'a2', name: 'الدلتا للخدمات اللوجستية', ownerType: 'company', code: 'DELTA', creditLimit: 30000, receivable: 33800, status: 'active', overLimit: true),
        AdminAccount(id: 'a3', name: 'مصنع الإسكندرية للبلاستيك', ownerType: 'client', code: 'ALX-PL', creditLimit: 20000, receivable: 8600, status: 'active'),
        AdminAccount(id: 'a4', name: 'شركة بورسعيد للتجارة', ownerType: 'company', code: 'PSD', creditLimit: 15000, receivable: 15000, status: 'suspended'),
      ];

  static List<AdminTicket> tickets() => [
        AdminTicket(
          id: 't-1',
          subject: 'مشكلة في الطريق — ORD-4412',
          body: 'السبب: عطل في الشاحنة\nملاحظة السائق: واقف على طريق الإسكندرية الصحراوي',
          status: 'open',
          requesterName: 'محمود سيد',
          companyName: 'شركة النيل للنقل',
          createdAt: DateTime(2026, 12, 4, 1, 40),
        ),
        AdminTicket(
          id: 't-2',
          subject: 'استفسار عن فاتورة',
          body: 'محتاج تفاصيل فاتورة الشحنة الأخيرة.',
          status: 'answered',
          requesterName: 'سارة فؤاد',
          companyName: 'مصنع الدلتا',
          createdAt: DateTime(2026, 12, 3, 20, 10),
        ),
      ];

  static List<PartnerApplication> partnerApplications() => [
        PartnerApplication(
          id: 'app-1',
          status: 'pending',
          fullName: 'TEST سواق جديد',
          phone: '+201000000022',
          email: 'driver@zcargo.test',
          vehicleType: 'ربع نقل',
          plateNo: 'TEST-7777',
          licenseNo: 'LIC-7777',
          createdAt: DateTime(2026, 12, 4, 10, 30),
        ),
      ];

  static List<CodCollection> cod() => [
        CodCollection(id: 'cod-1', status: 'short', tripId: 'trip-9003', tripStatus: 'delivered', expectedAmount: 4200, collectedAmount: 3850, netPayable: 3740, commission: 504, handlingFee: 63, createdAt: DateTime(2026, 12, 2, 18, 30)),
        CodCollection(id: 'cod-2', status: 'collected', tripId: 'trip-9001', tripStatus: 'in_transit', expectedAmount: 3775, collectedAmount: 3775, netPayable: 3322, commission: 453, handlingFee: 57, createdAt: DateTime(2026, 12, 3, 15, 10)),
        CodCollection(id: 'cod-3', status: 'pending', tripId: 'trip-9004', tripStatus: 'assigned', expectedAmount: 1420, createdAt: DateTime(2026, 12, 3, 13, 5)),
        CodCollection(id: 'cod-4', status: 'settled', tripId: 'trip-9002', tripStatus: 'completed', expectedAmount: 2460, collectedAmount: 2460, netPayable: 2165, commission: 295, handlingFee: 37, createdAt: DateTime(2026, 12, 1, 9, 45)),
      ];
}

/// مستودع عرض: يرجع البيانات نفسها دائمًا، ويقبل الكتابات بصمت.
class DemoAdminRepository implements AdminRepository {
  DemoAdminRepository({this.latency = Duration.zero});

  final Duration latency;

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  @override
  Future<Result<AdminSummary>> overview() async {
    await _wait();
    return Success(AdminDemoData.summary());
  }

  @override
  Future<Result<List<DailyPoint>>> daily({int days = 7}) async {
    await _wait();
    return Success(AdminDemoData.daily());
  }

  @override
  Future<Result<List<AdminOrder>>> orders({String? status, int limit = 100}) async {
    await _wait();
    final rows = AdminDemoData.orders();
    final filtered = status == null || status == 'all'
        ? rows
        : rows.where((o) => o.status == status).toList(growable: false);
    return Success(filtered);
  }

  @override
  Future<Result<List<TruckType>>> truckTypes() async {
    await _wait();
    return Success(AdminDemoData.truckTypes());
  }

  @override
  Future<Result<List<FleetTruck>>> fleet() async {
    await _wait();
    return Success(AdminDemoData.fleet());
  }

  @override
  Future<Result<List<DriverRow>>> drivers() async {
    await _wait();
    return Success(AdminDemoData.drivers());
  }

  @override
  Future<Result<List<AssignableDriver>>> assignableDrivers() async {
    await _wait();
    return Success([
      for (final d in AdminDemoData.drivers())
        AssignableDriver(id: d.id, name: d.name, status: d.status ?? 'active', companyName: 'شريك تجريبي', truckId: 't-${d.id}', truckPlate: 'ا ب ج ١٢٣٤', truckStatus: 'available', truckTypeName: 'نقل 5 طن'),
    ]);
  }

  @override
  Future<Result<List<DriverSuggestion>>> driverSuggestions(String orderId) async {
    await _wait();
    return Success(<DriverSuggestion>[
      const DriverSuggestion(
        driverId: 'd-1',
        name: 'محمود عبد الرحمن',
        truckId: 't-1',
        plateNo: 'ا ب ج ٤٨٢١',
        truckTypeName: 'جامبو',
        companyName: 'شريك تجريبي',
        rating: 4.8,
        distanceKm: 3.2,
        activeTrips: 0,
        score: 92.4,
        reasons: <String>['نفس الشركة', 'نوع العربية مطابق', 'فاضي دلوقتي', 'على بعد 3.2 كم'],
      ),
      const DriverSuggestion(
        driverId: 'd-2',
        name: 'سيد إبراهيم',
        truckId: 't-2',
        plateNo: 'د هـ و ١٩٣٠',
        truckTypeName: 'نقل 5 طن',
        companyName: 'شركة النيل',
        rating: 4.4,
        distanceKm: 11.7,
        activeTrips: 1,
        score: 41.2,
        reasons: <String>['مشغول برحلة واحدة', 'على بعد 11.7 كم'],
      ),
    ]);
  }

  @override
  Future<Result<List<IntlTariff>>> intlTariffs() async {
    await _wait();
    return Success(AdminDemoData.intlTariffs());
  }

  @override
  Future<Result<void>> setIntlTariffAmount(String id, double amount) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<List<CurrencyNote>>> currencyNotes() async {
    await _wait();
    return Success(<CurrencyNote>[
      const CurrencyNote(code: 'USD', noteValue: 100),
      const CurrencyNote(code: 'SAR', noteValue: 100),
      const CurrencyNote(code: 'LYD', noteValue: 100),
    ]);
  }

  @override
  Future<Result<void>> setCurrencyNote(String code, double noteValue) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<List<CurrencyRate>>> currencyRates() async {
    await _wait();
    return Success(<CurrencyRate>[
      const CurrencyRate(code: 'USD', egpPerUnit: 54.0731, convertToEgp: true, source: 'cbe_auto', updatedAt: '2026-12-07T08:00:00.000Z', isAutomatic: true),
      const CurrencyRate(code: 'SAR', egpPerUnit: 14.4095, convertToEgp: true, source: 'cbe_auto', updatedAt: '2026-12-07T08:00:00.000Z', isAutomatic: true),
    ]);
  }

  @override
  Future<Result<void>> setCurrencyRate(
    String code,
    double egpPerUnit, {
    bool? convertToEgp,
    String? source,
    bool override = false,
  }) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<CurrencyRateRefresh>> refreshCurrencyRates() async {
    await _wait();
    return const Success(CurrencyRateRefresh(
      ok: true,
      asOf: '07 Dec 2026',
      written: <String>['USD', 'SAR'],
      skipped: <String>['LYD'],
    ));
  }

  @override
  Future<Result<String>> createTrip(String orderId) async {
    await _wait();
    return const Success('trip-new');
  }

  @override
  Future<Result<List<AdminAccount>>> accounts() async {
    await _wait();
    return Success(AdminDemoData.accounts());
  }

  @override
  Future<Result<List<CodCollection>>> cod({String? status}) async {
    await _wait();
    final rows = AdminDemoData.cod();
    final filtered = status == null || status == 'all'
        ? rows
        : rows.where((c) => c.status == status).toList(growable: false);
    return Success(filtered);
  }

  @override
  Future<Result<void>> assignTrip({
    required String tripId,
    required String truckId,
    required String driverId,
  }) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<BroadcastPreview>> previewBroadcast({
    required String audience,
    required String title,
    required String body,
  }) async =>
      const Success(BroadcastPreview(count: 4, total: 4, overLimit: false));

  @override
  Future<Result<void>> sendBroadcast({
    required String audience,
    required String title,
    required String body,
  }) async =>
      const Success<void>(null);

  @override
  Future<Result<List<AdminBroadcast>>> broadcasts({int limit = 50}) async =>
      const Success<List<AdminBroadcast>>([]);

  @override
  Future<Result<void>> postponeOrder({
    required String orderId,
    required DateTime windowStart,
    required DateTime windowEnd,
    required String reason,
  }) async =>
      const Success<void>(null);

  @override
  Future<Result<void>> overrideTrip({
    required String tripId,
    required String status,
    required String reason,
  }) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setDriverStatus({
    required String driverId,
    required String status,
    required String reason,
  }) async {
    await _wait();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setAccountStatus({
    required String accountId,
    required String status,
    required String reason,
  }) async {
    await _wait();
    return const Success<void>(null);
  }

  /// مستندان مستنيان قرار + واحد مرفوض، عشان شاشة المراجعة تتعرض في الاختبارات.
  final List<AdminDocument> documentsSeed = [
    AdminDocument(
      id: 'doc-1',
      kind: 'driver_document',
      status: 'confirmed',
      fileName: 'license.png',
      docType: 'license',
      createdAt: DateTime(2026, 12, 1, 9),
    ),
    AdminDocument(
      id: 'doc-2',
      kind: 'truck_document',
      status: 'confirmed',
      fileName: 'insurance.pdf',
      docType: 'insurance',
      createdAt: DateTime(2026, 12, 2, 10),
    ),
    AdminDocument(
      id: 'doc-3',
      kind: 'driver_document',
      status: 'rejected',
      fileName: 'permit.png',
      docType: 'permit',
      reviewNote: 'الصورة غير واضحة',
      createdAt: DateTime(2026, 11, 28, 8),
      reviewedAt: DateTime(2026, 11, 29, 8),
    ),
  ];

  @override
  Future<Result<List<PartnerApplication>>> partnerApplications({String status = 'pending'}) async {
    await _wait();
    return Success(AdminDemoData.partnerApplications().where((a) => a.status == status).toList(growable: false));
  }

  @override
  Future<Result<PartnerApplicationDetails>> partnerApplicationDetails(String applicationId) async {
    await _wait();
    return Success(PartnerApplicationDetails(
      application: AdminDemoData.partnerApplications().first,
      documents: const <PartnerDocument>[],
    ));
  }

  @override
  Future<Result<String>> partnerDocumentUrl(String fileId) async {
    await _wait();
    return const Success('https://example.invalid/doc');
  }

  @override
  Future<Result<Uint8List>> partnerDocumentBytes(String fileId) async {
    await _wait();
    return Success(Uint8List(0));
  }

  @override
  Future<Result<void>> approvePartner(String applicationId) async {
    await _wait();
    return const Success(null);
  }

  @override
  Future<Result<void>> rejectPartner(String applicationId, String reason) async {
    await _wait();
    return const Success(null);
  }

  @override
  Future<Result<List<AdminTicket>>> supportTickets() async {
    await _wait();
    return Success(AdminDemoData.tickets());
  }

  @override
  Future<Result<List<PricingCompany>>> pricingCompanies() async {
    await _wait();
    return const Success(<PricingCompany>[
      PricingCompany(id: 'co-1', name: 'شركة النيل'),
      PricingCompany(id: 'co-2', name: 'شركة الدلتا'),
    ]);
  }

  @override
  Future<Result<CompanyPricing?>> pricingRules(String companyId) async {
    await _wait();
    if (companyId == 'co-2') {
      return const Success<CompanyPricing?>(CompanyPricing(
        companyId: 'co-2',
        baseFare: 300,
        perKmOverrides: <String, double>{'truck_10t': 20},
        taxPercent: 14,
        hasRow: true,
      ));
    }
    return const Success<CompanyPricing?>(null);
  }

  @override
  Future<Result<CompanyPricing>> savePricingRules(String companyId, CompanyPricing rules) async {
    await _wait();
    return Success(CompanyPricing(
      companyId: companyId,
      baseFare: rules.baseFare,
      perTonOverFirst: rules.perTonOverFirst,
      coolingFee: rules.coolingFee,
      waitingPerHour: rules.waitingPerHour,
      perKmOverrides: rules.perKmOverrides,
      taxPercent: rules.taxPercent,
      hasRow: true,
    ));
  }

  @override
  Future<Result<AdminTicket>> setTicketStatus(String ticketId, String status) async {
    await _wait();
    final row = AdminDemoData.tickets().firstWhere((t) => t.id == ticketId);
    return Success(AdminTicket(
      id: row.id,
      subject: row.subject,
      body: row.body,
      status: status,
      requesterName: row.requesterName,
      companyName: row.companyName,
      orderId: row.orderId,
      createdAt: row.createdAt,
    ));
  }

  @override
  Future<Result<List<AdminDocument>>> documents({String? status}) async {
    await _wait();
    final rows = status == null
        ? documentsSeed
        : documentsSeed.where((d) => d.status == status).toList(growable: false);
    return Success(rows);
  }

  @override
  Future<Result<void>> reviewDocument(String documentId, {required bool accept, String? note}) async {
    await _wait();
    final index = documentsSeed.indexWhere((d) => d.id == documentId);
    if (index < 0) return Err(ApiException(code: 'file_not_found', message: 'file_not_found', statusCode: 404));
    documentsSeed[index] = documentsSeed[index].withReview(accept ? 'confirmed' : 'rejected', note: note);
    return const Success(null);
  }

  @override
  Future<Result<String>> documentUrl(String documentId) async {
    await _wait();
    return Success('https://files.test/$documentId');
  }

  final List<RbacGrant> grantsSeed = [
    RbacGrant(id: 'g1', roleCode: 'company_admin', companyId: 'c1'),
  ];

  @override
  Future<Result<List<RbacRole>>> rbacRoles() async {
    await _wait();
    return const Success([
      RbacRole(code: 'company_admin', nameAr: 'مدير شركة', scope: 'company'),
      RbacRole(code: 'dispatcher', nameAr: 'موزّع', scope: 'company'),
      RbacRole(code: 'finance_manager', nameAr: 'مدير مالي', scope: 'platform'),
    ]);
  }

  @override
  Future<Result<List<RbacProfile>>> rbacProfiles() async {
    await _wait();
    return const Success([
      RbacProfile(id: 'p1', role: 'client', fullName: 'أحمد سمير', companyName: 'شركة النيل', companyId: 'c1'),
      RbacProfile(id: 'p2', role: 'driver', fullName: 'محمود عبد الله', companyName: 'شركة النيل', companyId: 'c1'),
    ]);
  }

  @override
  Future<Result<List<RbacGrant>>> rbacGrants(String profileId) async {
    await _wait();
    return Success(profileId == 'p1' ? grantsSeed : const <RbacGrant>[]);
  }

  @override
  Future<Result<void>> grantRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  }) async {
    await _wait();
    grantsSeed.add(RbacGrant(id: 'g-${grantsSeed.length + 1}', roleCode: roleCode, companyId: companyId));
    return const Success(null);
  }

  @override
  Future<Result<OrderPii>> orderPii(String orderId) async {
    await Future<void>.delayed(latency);
    return const Success(OrderPii(recipientName: 'عميل تجربة', recipientPhone: '+201000000001'));
  }

  @override
  Future<Result<void>> revokeRole({
    required String profileId,
    required String roleCode,
    String? companyId,
    required String reason,
  }) async {
    await _wait();
    grantsSeed.removeWhere((g) => g.roleCode == roleCode);
    return const Success(null);
  }

  @override
  Future<Result<void>> settleCod(String collectionId) async {
    await _wait();
    return const Success<void>(null);
  }
}
