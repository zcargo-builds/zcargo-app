import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/driver/data/driver_access.dart';
import 'package:zcargo_app/features/driver/data/driver_cod_repository.dart';
import 'package:zcargo_app/features/driver/data/driver_repository.dart';
import 'package:zcargo_app/features/driver/model/driver_stage.dart';
import 'package:zcargo_app/features/driver/model/driver_trip.dart';

/// بديل اختبارات فقط (ليس جزءاً من التطبيق): رحلات بحقول كاملة وانتقالات في الذاكرة
/// لتصوير الشاشات واختبار سلوكها دون شبكة.
class FakeDriverRepository implements DriverRepository, NotedDriverRepository, DriverCodRepository {
  FakeDriverRepository({List<DriverTrip>? seed, this.failLoad = false, this.denyCod = false})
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
      // موعد تحميل مجدول: كارت الرحلة وكارت الملاحة لازم يعرضوه.
      pickupWindowStart: DateTime(2026, 12, 11, 9, 0),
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
      id: 'trip-8988',
      orderId: 'ord-0975',
      status: 'delivered',
      orderReference: 'GIZ-6120',
      pickupAddress: 'العبور، سوق الجملة',
      dropoffAddress: 'الجيزة، الهرم',
      truckPlate: 'ح ن س ٥٥٩٠',
      truckClass: 'نقل ٥ طن',
      weightKg: 4800,
      distanceKm: 71,
      fareAmount: 780,
      codAmount: 780,
      codStatus: 'expected',
      cargo: 'خضروات وفاكهة',
      startedAt: DateTime(2026, 12, 3, 8, 30),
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
      codStatus: t.codStatus,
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

  @override
  Future<Result<void>> refuse({required String tripId, required String note}) async => const Success<void>(null);
}

class FakeDriverAccess implements DriverAccessChecker {
  FakeDriverAccess(this.role, {this.fail = false});

  final String role;
  final bool fail;

  @override
  Future<Result<DriverAccess>> check() async => fail
      ? const Err<DriverAccess>(ApiException(code: 'network_unavailable', message: 'network_unavailable'))
      : Success(DriverAccess(role: role));
}
