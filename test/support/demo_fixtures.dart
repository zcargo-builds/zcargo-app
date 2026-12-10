// بيانات عرض للاختبارات فقط (goldens وشاشات المعاينة).
// ليست جزءًا من التطبيق ولا تُشحن معه: التطبيق الحقيقي لا يعرض إلا ما يصل من الـAPI.
import 'package:zcargo_app/features/cod/data/cod_repository.dart';
import 'package:zcargo_app/features/cod/model/cod.dart';
import 'package:zcargo_app/features/driver/data/driver_repository.dart';
import 'package:zcargo_app/features/driver/model/driver_trip.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/trip_event.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/order_rating.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';
import 'package:zcargo_app/features/trips/data/tracking_repository.dart';
import 'package:zcargo_app/features/trips/model/trip_tracking.dart';
import 'package:zcargo_app/features/wallet/data/wallet_repository.dart';
import 'package:zcargo_app/features/wallet/model/wallet.dart';
import 'package:zcargo_app/core/auth/auth_repository.dart';
import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/token_store.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/orders/model/shipment_box.dart';

/// بيانات عرض (demo) لعرض الشاشات قبل تشغيل الـAPI.
/// ليست بيانات حقيقية ولا تُستخدم في الإنتاج.
class DemoData {
  const DemoData._();

  static final List<Order> orders = [
    Order(
      id: 'ord-1001',
      status: 'confirmed',
      clientReference: 'NILE-1044',
      pickupAddress: 'ميناء الإسكندرية، رصيف ٤',
      dropoffAddress: 'مدينة نصر، القاهرة',
      weightKg: 6000,
      cargoDescription: 'بضائع عامة',
      priceTotal: 1250.50,
      tripId: 'trip-9001',
      createdAt: DateTime(2026, 12, 3, 8, 15),
    ),
    Order(
      id: 'ord-1002',
      status: 'in_transit',
      clientReference: 'DELTA-2210',
      pickupAddress: 'برج العرب، الإسكندرية',
      dropoffAddress: 'طنطا، الغربية',
      weightKg: 4200,
      cargoDescription: 'مواد بناء',
      priceTotal: 980,
      tripId: 'trip-9001',
      // موعد تحميل مجدول: الشاشة لازم تعرضه بتوقيت الجهاز، مش تخفيه.
      pickupWindowStart: DateTime(2026, 12, 11, 9, 0),
      createdAt: DateTime(2026, 12, 2, 14, 40),
    ),
    // طلب بالكراتين: نفس أرقام الخادم لـ20 كرتونة 99×99×99 وزن 4 كجم
    // (فعلي 80، حجمي 3234.3 بمعامل 6000، والمحتسب هو الحجمي).
    Order(
      id: 'ord-1004',
      status: 'confirmed',
      clientReference: 'ALX-3320',
      pickupAddress: 'سموحة، الإسكندرية',
      dropoffAddress: 'شبرا الخيمة، القليوبية',
      cargoDescription: 'كراتين تعبئة',
      priceTotal: 3966.59,
      createdAt: DateTime(2026, 12, 10, 12, 20),
      boxes: const [
        ShipmentBox(lengthCm: 99, widthCm: 99, heightCm: 99, weightKg: 4, quantity: 20),
      ],
      actualWeightKg: 80,
      volumetricWeightKg: 3234.33,
      chargeableWeightKg: 3234.33,
      chargeableBasis: 'volumetric',
    ),
    Order(
      id: 'ord-1003',
      status: 'delivered',
      clientReference: 'CAI-8891',
      pickupAddress: 'العاشر من رمضان',
      dropoffAddress: '٦ أكتوبر، الجيزة',
      weightKg: 10500,
      cargoDescription: 'أجهزة كهربائية',
      priceTotal: 2100,
      createdAt: DateTime(2026, 12, 1, 9, 5),
    ),
  ];

  static final List<TripPosition> positions = [
    const TripPosition(lat: 30.787, lng: 30.700, speedMps: 20),
    const TripPosition(lat: 30.820, lng: 30.760, speedMps: 22),
    const TripPosition(lat: 30.870, lng: 30.830, speedMps: 18),
    const TripPosition(lat: 30.910, lng: 30.890, speedMps: 24),
  ];

  static final TripRoute route = TripRoute(
    planned: const RouteLeg(
      points: [
        TripPosition(lat: 30.760, lng: 30.680),
        TripPosition(lat: 30.800, lng: 30.720),
        TripPosition(lat: 30.850, lng: 30.800),
        TripPosition(lat: 30.910, lng: 30.890),
        TripPosition(lat: 30.960, lng: 30.950),
      ],
      distanceKm: 42.5,
      durationMin: 55,
    ),
    remaining: const RouteLeg(
      points: [
        TripPosition(lat: 30.910, lng: 30.890),
        TripPosition(lat: 30.935, lng: 30.920),
        TripPosition(lat: 30.960, lng: 30.950),
      ],
      distanceKm: 9.8,
      durationMin: 14,
    ),
    trail: const [
      TripPosition(lat: 30.760, lng: 30.680),
      TripPosition(lat: 30.820, lng: 30.760),
      TripPosition(lat: 30.910, lng: 30.890),
    ],
  );

  static final TripTracking tracking = TripTracking(
    tripId: 'trip-9001',
    status: 'in_transit',
    lastPosition: positions.last,
    distanceToNextStopKm: 8.4,
    stops: [
      const TripStop(seq: 1, kind: 'pickup', address: 'برج العرب، الإسكندرية'),
      const TripStop(seq: 2, kind: 'dropoff', address: 'طنطا، الغربية'),
    ],
  );

  static final Wallet wallet = const Wallet(
    accountId: 'acc-1',
    available: 48250.75,
    held: 3200,
    creditLimit: 20000,
    accountName: 'شركة النيل للشحن',
  );

  static final List<WalletTransaction> transactions = [
    WalletTransaction(
      id: 'tx-1',
      kind: 'topup',
      amount: 25000,
      reference: 'شحن المحفظة — تحويل بنكي',
      createdAt: DateTime(2026, 12, 3, 10, 12),
    ),
    WalletTransaction(
      id: 'tx-2',
      kind: 'charge',
      amount: -1250.50,
      reference: 'دفع مقدّم — NILE-1044',
      createdAt: DateTime(2026, 12, 3, 8, 20),
    ),
    WalletTransaction(
      id: 'tx-3',
      kind: 'cod_settlement',
      amount: 980,
      reference: 'تسوية تحصيل — DELTA-2210',
      createdAt: DateTime(2026, 12, 2, 19, 45),
    ),
  ];

  static final List<CodCollection> collections = [
    CodCollection(
      id: 'cod-1',
      status: 'collected',
      tripId: 'trip-9001',
      expectedAmount: 980,
      collectedAmount: 950,
      orderReference: 'DELTA-2210',
    ),
    CodCollection(
      id: 'cod-2',
      status: 'pending',
      tripId: 'trip-9001',
      expectedAmount: 2100,
      orderReference: 'CAI-8891',
    ),
  ];

  static final List<DriverTrip> driverTrips = [
    DriverTrip(
      id: 'trip-9001',
      status: 'in_transit',
      orderReference: 'DELTA-2210',
      pickupAddress: 'برج العرب، الإسكندرية',
      dropoffAddress: 'طنطا، الغربية',
      truckPlate: 'س ط د ٤٨٢١',
      // موعد تحميل مجدول: السواق لازم يشوفه في كارت الرحلة وكارت الملاحة.
      pickupWindowStart: DateTime(2026, 12, 11, 9, 0),
    ),
    DriverTrip(
      id: 'trip-9002',
      status: 'assigned',
      orderReference: 'NILE-1044',
      pickupAddress: 'ميناء الإسكندرية، رصيف ٤',
      dropoffAddress: 'مدينة نصر، القاهرة',
      truckPlate: 'أ ب ج ١٩٧٣',
    ),
  ];

  static const List<TripAction> actions = [
    TripAction(action: 'arrive_pickup', label: 'وصلت نقطة الاستلام'),
    TripAction(action: 'load', label: 'تم التحميل'),
    TripAction(action: 'start', label: 'بدء الرحلة'),
  ];
}

class DemoOrdersRepository implements OrdersRepository {
  @override
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async => throw UnimplementedError('tripEvents');

  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) async =>
      Success(DemoData.orders);

  @override
  Future<Result<Order>> byId(String id) async =>
      Success(DemoData.orders.firstWhere((o) => o.id == id, orElse: () => DemoData.orders.first));

  @override
  Future<Result<OrderQuoteResult>> create({
    List<ShipmentBox>? boxes,
    required String pickupAddress,
    required String dropoffAddress,
    double? weightKg,
    double? volumeM3,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    String? cargoDescription,
    bool requiresCooling = false,
    String? truckTypeId,
    String? clientReference,
    String? recipientName,
    String? recipientPhone,
    DateTime? pickupWindowStart,
    DateTime? pickupWindowEnd,
    String scope = 'domestic',
    String? intlLaneId,
    String? originCountry,
    String? destinationCountry,
    String? incoterm,
    String? mode,
  }) async =>
      throw UnimplementedError('demo fixtures never create orders');

  @override
  Future<Result<Quote>> quote(String orderId, {String? mode}) async =>
      throw UnimplementedError('demo fixtures never quote orders');

  @override
  Future<Result<OrderRating?>> rating(String orderId) async =>
      throw UnimplementedError('demo fixtures never rate orders');

  @override
  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) async =>
      throw UnimplementedError('demo fixtures never rate orders');
}

class DemoTrackingRepository implements TrackingRepository {
  @override
  Future<Result<TripTracking>> tracking(String tripId) async => Success(DemoData.tracking);

  @override
  Future<Result<List<TripPosition>>> positions(String tripId, {int limit = 200}) async =>
      Success(DemoData.positions);

  @override
  Future<Result<TripRoute>> route(String tripId) async => Success(DemoData.route);
}

class DemoWalletRepository implements WalletRepository {
  @override
  Future<Result<List<String>>> accountIds() async => const Success(['acc-1']);

  @override
  Future<Result<Wallet>> wallet(String accountId) async => Success(DemoData.wallet);

  @override
  Future<Result<List<WalletTransaction>>> transactions(String accountId, {int limit = 50}) async =>
      Success(DemoData.transactions);

  @override
  Future<Result<Wallet>> topUp(String accountId, double amount, {String? method}) async =>
      Success(DemoData.wallet);
}

class DemoCodRepository implements CodRepository {
  @override
  Future<Result<List<CodCollection>>> list({String? status}) async => Success(DemoData.collections);

  @override
  Future<Result<CodPreview>> preview(String id) async => const Success(CodPreview(
        expectedAmount: 980,
        commission: 49,
        handlingFee: 15,
        netToCompany: 916,
        holdDays: 3,
      ));

  @override
  Future<Result<CodCollection>> collect(String id, double amount) async =>
      Success(DemoData.collections.first);

  @override
  Future<Result<void>> settle(String id) async => const Success<void>(null);
}

class DemoDriverRepository implements DriverRepository {
  @override
  Future<Result<List<DriverTrip>>> trips({bool activeOnly = false}) async =>
      Success(DemoData.driverTrips);

  @override
  Future<Result<List<TripAction>>> actions(String tripId) async => Success(DemoData.actions);

  @override
  Future<Result<void>> transition(String tripId, String action, {double? lat, double? lng}) async =>
      const Success<void>(null);
}


/// جلسة عرض بحالة مسجّلة جاهزة — للاختبارات فقط.
class DemoSessionCubit extends SessionCubit {
  DemoSessionCubit({
    required UserRole role,
    String email = 'ops@nile-logistics.example',
    String? companyId = 'شركة النيل للشحن',
    Set<String> permissions = const <String>{},
  }) : super(auth: AuthRepository(tokens: TokenStore()), tokens: TokenStore()) {
    emit(SessionActive(
      profileId: 'demo-profile',
      role: role,
      email: email,
      companyId: companyId,
      permissions: permissions,
    ));
  }
}
