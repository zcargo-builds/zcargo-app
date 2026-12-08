import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/model/client_models.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';

const fakeTrucks = [
  TruckTypeOption(id: 't1', code: 'quarter', nameAr: 'ربع نقل', maxWeightKg: 1500, maxVolumeM3: 12, sortOrder: 10),
  TruckTypeOption(id: 't2', code: 'jumbo', nameAr: 'جامبو', maxWeightKg: 4000, maxVolumeM3: 25, sortOrder: 20),
  TruckTypeOption(id: 't3', code: 'truck_5t', nameAr: 'نقل 5 طن', maxWeightKg: 5000, maxVolumeM3: 30, sortOrder: 30),
];

class FakeClientRepo implements ClientRepository {
  final saved = <Map<String, dynamic>>[];
  var list = <SavedAddress>[
    const SavedAddress(id: 'a1', label: 'البيت', address: 'الإسكندرية - سموحة - شارع 14', lat: 31.2, lng: 29.9, isDefault: true),
    const SavedAddress(id: 'a2', label: 'المخزن', address: 'القاهرة - مدينة نصر - شارع 9', lat: 30.06, lng: 31.32),
  ];
  @override
  Future<Result<List<SavedAddress>>> addresses() async => Success(list);
  @override
  Future<Result<List<TruckTypeOption>>> truckTypes() async => const Success(fakeTrucks);
  @override
  Future<Result<SavedAddress>> addAddress({required String label, required String address, double? lat, double? lng, String? contactName, String? contactPhone, bool isDefault = false}) async {
    saved.add({'label': label, 'address': address, 'lat': lat, 'lng': lng, 'phone': contactPhone});
    return Success(SavedAddress(id: 'new', label: label, address: address, lat: lat, lng: lng, contactPhone: contactPhone));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class FakeOrdersRepo implements OrdersRepository {
  Map<String, dynamic>? last;
  @override
  Future<Result<OrderQuoteResult>> create({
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
    String scope = 'domestic',
    String? intlLaneId,
    String? originCountry,
    String? destinationCountry,
    String? incoterm,
    String? mode,
  }) async {
    last = {'w': weightKg, 'v': volumeM3, 'truck': truckTypeId, 'desc': cargoDescription, 'plat': pickupLat};
    return Success(OrderQuoteResult(
      order: Order(id: 'abcdef1234567890', status: 'confirmed', pickupAddress: pickupAddress, dropoffAddress: dropoffAddress),
      quote: const Quote(scope: 'domestic', total: 2995.46, currency: 'EGP', distanceKm: 183.03, distanceSource: 'computed', baseFare: 250, distanceFare: 2745.46, perKm: 15, weightFare: 0, taxPercent: 0, taxAmount: 0),
    ));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

