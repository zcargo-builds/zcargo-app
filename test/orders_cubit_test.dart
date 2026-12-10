import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/orders/cubit/orders_cubit.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/trip_event.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/orders/model/order_rating.dart';
import 'package:zcargo_app/features/orders/model/quote.dart';
import 'package:zcargo_app/features/orders/model/shipment_box.dart';

class FakeOrdersRepository implements OrdersRepository {
  @override
  Future<Result<List<TripEvent>>> tripEvents(String tripId) async => throw UnimplementedError('tripEvents');

  FakeOrdersRepository({this.orders = const <Order>[], this.error});

  final List<Order> orders;
  final ApiException? error;
  int calls = 0;
  String? lastStatus;

  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) async {
    calls++;
    lastStatus = status;
    final err = error;
    if (err != null) return Err<List<Order>>(err);
    return Success(orders);
  }

  @override
  Future<Result<Order>> byId(String id) async {
    final err = error;
    if (err != null) return Err<Order>(err);
    return Success(orders.firstWhere((o) => o.id == id));
  }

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
      throw UnimplementedError('create is not exercised by cubit tests');

  @override
  Future<Result<Quote>> quote(String orderId, {String? mode}) async =>
      throw UnimplementedError('quote is not exercised by cubit tests');

  @override
  Future<Result<OrderRating?>> rating(String orderId) async =>
      throw UnimplementedError('rating is not exercised by cubit tests');

  @override
  Future<Result<OrderRating>> rate(String orderId, {required int stars, String? comment}) async =>
      throw UnimplementedError('rate is not exercised by cubit tests');
}

void main() {
  test('emits loading then the orders from the API', () async {
    final repo = FakeOrdersRepository(orders: const [
      Order(id: 'o-1', status: 'confirmed', clientReference: 'NILE-1'),
    ]);
    final cubit = OrdersCubit(repo);

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([
        isA<OrdersState>().having((s) => s.loading, 'loading', true),
        isA<OrdersState>()
            .having((s) => s.loading, 'loading', false)
            .having((s) => s.orders.length, 'orders', 1),
      ]),
    );

    await cubit.load();
    await expectation;
    expect(repo.calls, 1);
  });

  test('keeps the error when the API fails', () async {
    final repo = FakeOrdersRepository(
      error: const ApiException(code: 'forbidden', message: 'role_not_allowed', statusCode: 403),
    );
    final cubit = OrdersCubit(repo);
    await cubit.load();
    expect(cubit.state.error?.code, 'forbidden');
    expect(cubit.state.orders, isEmpty);
  });

  test('passes the status filter to the repository', () async {
    final repo = FakeOrdersRepository();
    final cubit = OrdersCubit(repo);
    await cubit.load(status: 'in_transit');
    expect(repo.lastStatus, 'in_transit');
    expect(cubit.state.statusFilter, 'in_transit');
  });
}
