import '../../../core/api/api_client.dart';
import '../../../core/result/result.dart';

/// تحصيل النقدية عند التسليم من جهة السائق.
///
/// مربوط بمسارات السائق في الباكند (لا تحتاج finance.read ولا payments.capture):
///   POST /v1/driver/trips/:id/cod/collect  {collected, idempotencyKey, note?}
///   POST /v1/driver/trips/:id/cod/refuse   {note}
/// الباكند يرفض المبلغ الأكبر من المطلوب والمبلغ صفر (الرفض له مساره).
abstract class DriverCodRepository {
  Future<Result<void>> collect({
    required String tripId,
    required double collected,
    String? note,
  });

  Future<Result<void>> refuse({required String tripId, required String note});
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
    final key = 'cod-$tripId-${collected.toStringAsFixed(2)}';
    final result = await _api.postJson(
      '/v1/driver/trips/$tripId/cod/collect',
      body: {
        'collected': collected,
        'idempotencyKey': key,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
      idempotencyKey: key,
    );
    return result.fold((_) => const Success<void>(null), (e) => Err<void>(e));
  }

  @override
  Future<Result<void>> refuse({required String tripId, required String note}) async {
    final result = await _api.postJson(
      '/v1/driver/trips/$tripId/cod/refuse',
      body: {'note': note.trim()},
      idempotencyKey: 'cod-refuse-$tripId',
    );
    return result.fold((_) => const Success<void>(null), (e) => Err<void>(e));
  }
}
