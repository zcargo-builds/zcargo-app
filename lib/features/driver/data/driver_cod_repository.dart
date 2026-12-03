import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/api/json_util.dart';
import '../../../core/result/result.dart';

/// تحصيل النقدية عند التسليم من جهة السائق.
///
/// مربوط بـ GET /v1/cod?tripId و POST /v1/cod/:id/collect بالجسم الذي يقبله الباكند
/// (collected, idempotencyKey, note). هذه المسارات تطلب finance.read وpayments.capture،
/// وصلاحيات دور السائق في الـseed لا تتضمنهما، فتعود 403 حتى تُمنح.
abstract class DriverCodRepository {
  Future<Result<void>> collect({
    required String tripId,
    required double collected,
    String? note,
  });
}

class ApiDriverCodRepository implements DriverCodRepository {
  ApiDriverCodRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<void>> collect({
    required String tripId,
    required double collected,
    String? note,
  }) async {
    final lookup = await _api.getJson(Endpoints.cod, query: {'tripId': tripId, 'limit': 1});
    final error = lookup.errorOrNull;
    if (error != null) return Err<void>(error);
    final rows = asList(lookup.valueOrNull ?? const <String, dynamic>{}, ['collections']);
    final id = rows.isEmpty ? null : asString(rows.first, ['id']);
    if (id == null) {
      return Err<void>(ApiException(code: 'cod_not_registered', message: 'لا يوجد تحصيل مسجّل لهذه الرحلة'));
    }
    final result = await _api.postJson(
      Endpoints.codCollect(id),
      body: {
        'collected': collected,
        'idempotencyKey': 'cod-$id-${collected.toStringAsFixed(2)}',
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
      idempotencyKey: 'cod-$id-${collected.toStringAsFixed(2)}',
    );
    return result.fold((_) => const Success<void>(null), (e) => Err<void>(e));
  }
}
