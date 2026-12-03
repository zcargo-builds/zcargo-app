import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/api/endpoints.dart';
import 'package:zcargo_app/core/offline/offline_queue.dart';
import 'package:zcargo_app/features/driver/data/driver_action_sync.dart';

void main() {
  test('an offline transition keeps its path, body and the same key as the live call', () async {
    final queue = OfflineQueue(storage: MemoryQueueStorage());
    final sync = DriverActionSync(ApiClient(baseUrl: 'http://127.0.0.1:1', tokenProvider: () async => null), queue);

    await sync.enqueueTransition('trip-1', 'in_transit', note: 'تم التحميل');
    final pending = await queue.pending();

    expect(pending.length, 1);
    expect(pending.first.path, Endpoints.tripTransition('trip-1'));
    expect(pending.first.body['to'], 'in_transit');
    expect(pending.first.body['note'], 'تم التحميل');
    // نفس مفتاح الإرسال المباشر: الخادم يشوفه تكرار لنفس الإجراء.
    expect(pending.first.idempotencyKey, 'trip-trip-1-in_transit');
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
