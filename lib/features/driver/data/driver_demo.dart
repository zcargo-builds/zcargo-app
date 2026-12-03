import '../../../core/api/api_exception.dart';
import '../../../core/result/result.dart';
import '../model/driver_stage.dart';
import '../model/driver_trip.dart';
import 'driver_cod_repository.dart';
import 'driver_repository.dart';

/// بيانات عرض للسائق (لا تستخدم في الإنتاج): رحلات بحقول لوجستية كاملة
/// وانتقالات حالة تعمل في الذاكرة، لعرض الشاشات قبل توفر حساب سائق حي.
class DriverDemoRepository implements DriverRepository, NotedDriverRepository, DriverCodRepository {
  DriverDemoRepository({List<DriverTrip>? seed, this.failLoad = false, this.denyCod = false})
      : _trips = List<DriverTrip>.of(seed ?? sampleTrips);

  final List<DriverTrip> _trips;
  final bool failLoad;
  final bool denyCod;

  static final List<DriverTrip> sampleTrips = [
    DriverTrip(
      id: 'trip-9001',
      orderId: 'ord-1002',
      status: 'in_transit',
      orderReference: 'DELTA-2210',
      pickupAddress: 'برج العرب، الإسكندرية',
      dropoffAddress: 'طنطا، الغربية',
      truckPlate: 'س ط د ٤٨٢١',
      truckClass: 'نقل ١٠ طن',
      weightKg: 9200,
      distanceKm: 118,
      fareAmount: 1480,
      codAmount: 1480,
      cargo: 'مواد بناء',
      startedAt: DateTime(2026, 12, 3, 17, 40),
    ),
    DriverTrip(
      id: 'trip-9002',
      orderId: 'ord-1001',
      status: 'assigned',
      orderReference: 'NILE-1044',
      pickupAddress: 'ميناء الإسكندرية، رصيف ٤',
      dropoffAddress: 'مدينة نصر، القاهرة',
      truckPlate: 'أ ب ج ١٩٧٣',
      truckClass: 'تريلا',
      weightKg: 22000,
      distanceKm: 224,
      fareAmount: 3650,
      codAmount: 0,
      cargo: 'حاويات أجهزة كهربائية',
      startedAt: DateTime(2026, 12, 3, 19, 5),
    ),
    DriverTrip(
      id: 'trip-9003',
      orderId: 'ord-0997',
      status: 'at_pickup',
      orderReference: 'CAI-8891',
      pickupAddress: 'العاشر من رمضان، المنطقة الصناعية',
      dropoffAddress: '٦ أكتوبر، الجيزة',
      truckPlate: 'ق م ن ٣٣٠٢',
      truckClass: 'جامبو',
      weightKg: 3400,
      distanceKm: 96,
      fareAmount: 910,
      codAmount: 910,
      cargo: 'طرود تجارة إلكترونية',
      startedAt: DateTime(2026, 12, 3, 18, 20),
    ),
    DriverTrip(
      id: 'trip-8990',
      orderId: 'ord-0981',
      status: 'delivered',
      orderReference: 'SUEZ-5521',
      pickupAddress: 'السويس، المنطقة الحرة',
      dropoffAddress: 'مدينة نصر، القاهرة',
      truckPlate: 'س ط د ٤٨٢١',
      truckClass: 'نقل ١٠ طن',
      weightKg: 8700,
      distanceKm: 134,
      fareAmount: 1620,
      codAmount: 0,
      cargo: 'لفات ورق',
      startedAt: DateTime(2026, 12, 2, 9, 10),
    ),
    DriverTrip(
      id: 'trip-8975',
      orderId: 'ord-0960',
      status: 'failed',
      orderReference: 'MNF-3307',
      pickupAddress: 'شبين الكوم، المنوفية',
      dropoffAddress: 'بنها، القليوبية',
      truckPlate: 'ر ع ل ٧٧١٤',
      truckClass: 'ربع نقل',
      weightKg: 800,
      distanceKm: 58,
      fareAmount: 340,
      codAmount: 340,
      cargo: 'أثاث مكتبي',
      startedAt: DateTime(2026, 12, 1, 11, 30),
    ),
  ];

  @override
  Future<Result<List<DriverTrip>>> trips({bool activeOnly = false}) async {
    if (failLoad) return const Err<List<DriverTrip>>(ApiException(code: 'network_unavailable', message: 'network_unavailable'));
    return Success(List<DriverTrip>.of(_trips));
  }

  @override
  Future<Result<List<TripAction>>> actions(String tripId) async {
    final trip = _trips.firstWhere((t) => t.id == tripId);
    final next = DriverStage.next(trip.status);
    return Success([
      if (next != null) TripAction.fromStatus(next),
      if (DriverStage.canFail(trip.status)) TripAction.fromStatus('failed'),
    ]);
  }

  @override
  Future<Result<void>> transition(String tripId, String action, {double? lat, double? lng}) =>
      transitionTo(tripId, action);

  @override
  Future<Result<void>> transitionTo(String tripId, String to, {String? note}) async {
    final i = _trips.indexWhere((t) => t.id == tripId);
    if (i < 0) return const Err<void>(ApiException(code: 'trip_not_found', message: 'trip_not_found'));
    final t = _trips[i];
    _trips[i] = DriverTrip(
      id: t.id, status: to, orderId: t.orderId, orderReference: t.orderReference,
      pickupAddress: t.pickupAddress, dropoffAddress: t.dropoffAddress, truckPlate: t.truckPlate,
      truckClass: t.truckClass, weightKg: t.weightKg, distanceKm: t.distanceKm,
      fareAmount: t.fareAmount, codAmount: t.codAmount, cargo: t.cargo, startedAt: t.startedAt,
    );
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> collect({required String tripId, required double collected, String? note}) async {
    if (denyCod) {
      return const Err<void>(ApiException(code: 'forbidden', message: 'forbidden', statusCode: 403));
    }
    return const Success<void>(null);
  }
}
