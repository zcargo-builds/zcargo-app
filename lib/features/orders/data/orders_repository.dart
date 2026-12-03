import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/result/result.dart';
import '../model/order.dart';

abstract class OrdersRepository {
  Future<Result<List<Order>>> list({String? status, int? limit});
  Future<Result<Order>> byId(String id);
}

class ApiOrdersRepository implements OrdersRepository {
  ApiOrdersRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) async {
    final result = await _api.getJson(Endpoints.orders, query: {
      if (status != null) 'status': status,
      if (limit != null) 'limit': limit,
    });
    return result.fold(
      (json) {
        final raw = json['orders'];
        final list = raw is List ? raw : const <dynamic>[];
        return Success(list
            .whereType<Map>()
            .map((e) => Order.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false));
      },
      (error) => Err<List<Order>>(error),
    );
  }

  @override
  Future<Result<Order>> byId(String id) async {
    final result = await _api.getJson(Endpoints.order(id));
    return result.fold(
      (json) => Success(Order.fromJson(json)),
      (error) => Err<Order>(error),
    );
  }
}
