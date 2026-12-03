import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/api/endpoints.dart';
import 'package:zcargo_app/core/offline/offline_queue.dart';
import 'package:zcargo_app/features/driver/data/driver_action_sync.dart';

void main() {
  test('an offline action keeps its path, body and a stable key', () async {
    final queue = OfflineQueue(storage: MemoryQueueStorage());
    final sync = DriverActionSync(ApiClient(baseUrl: 'http://127.0.0.1:1', tokenProvider: () async => null), queue);

    final queued = await sync.enqueueTripAction('trip-1', 'load');
    final pending = await queue.pending();

    expect(pending.length, 1);
    expect(pending.first.path, Endpoints.tripActions('trip-1'));
    expect(pending.first.body['action'], 'load');
    expect(pending.first.idempotencyKey, queued.idempotencyKey);
  });

  test('maps server answers to flush outcomes', () {
    FlushOutcome of(int? status, [String code = 'x']) =>
        outcomeForApiError(ApiException(code: code, message: code, statusCode: status));

    expect(of(null), FlushOutcome.retryLater); // شبكة مقطوعة
    expect(of(409), FlushOutcome.duplicate); // نفس المفتاح اتنفذ قبل كده
    expect(of(400), FlushOutcome.duplicate); // إجراء غلط، مش هينجح بالتكرار
    expect(of(500), FlushOutcome.retryLater);
    expect(of(401), FlushOutcome.retryLater);
    expect(of(429), FlushOutcome.retryLater);
  });
}
