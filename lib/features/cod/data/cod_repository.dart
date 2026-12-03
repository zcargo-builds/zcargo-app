import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';
import '../model/cod.dart';

abstract class CodRepository {
  Future<Result<List<CodCollection>>> list({String? status});
  Future<Result<CodPreview>> preview(String id);
  Future<Result<CodCollection>> collect(String id, double amount);
  Future<Result<void>> settle(String id);
}

class ApiCodRepository implements CodRepository {
  ApiCodRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<CodCollection>>> list({String? status}) async {
    final result = await _api.getJson(Endpoints.cod, query: {
      if (status != null) 'status': status,
    });
    return result.fold(
      (json) => Success(asList(json, ['cod', 'collections', 'items'])
          .map(CodCollection.fromJson)
          .toList(growable: false)),
      (error) => Err<List<CodCollection>>(error),
    );
  }

  @override
  Future<Result<CodPreview>> preview(String id) async {
    final result = await _api.postJson(Endpoints.codPreview(id), body: const <String, dynamic>{});
    return result.fold(
      (json) => Success(CodPreview.fromJson(json)),
      (error) => Err<CodPreview>(error),
    );
  }

  @override
  Future<Result<CodCollection>> collect(String id, double amount) async {
    final result = await _api.postJson(
      Endpoints.codCollect(id),
      body: {'collectedAmount': amount},
      idempotencyKey: 'cod-collect-$id-${amount.toStringAsFixed(2)}',
    );
    return result.fold(
      (json) => Success(CodCollection.fromJson(json)),
      (error) => Err<CodCollection>(error),
    );
  }

  @override
  Future<Result<void>> settle(String id) async {
    final result = await _api.postJson(
      Endpoints.codSettle(id),
      body: const <String, dynamic>{},
      idempotencyKey: 'cod-settle-$id',
    );
    return result.fold(
      (_) => const Success<void>(null),
      (error) => Err<void>(error),
    );
  }
}
