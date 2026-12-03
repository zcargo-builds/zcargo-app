import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/core/api/api_exception.dart';
import 'package:zcargo_app/core/api/endpoints.dart';
import 'package:zcargo_app/core/offline/offline_queue.dart';
import 'package:zcargo_app/core/result/result.dart';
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

  QueuedAttachment proof() => const QueuedAttachment(
        kind: 'pickup_photo',
        contentType: 'image/jpeg',
        sizeBytes: 1024,
        localPath: '/tmp/proof.jpg',
        fileName: 'proof.jpg',
        tripId: 'trip-1',
      );

  test('a queued proof uploads before the transition, and only once', () async {
    final queue = OfflineQueue(storage: MemoryQueueStorage());
    var uploads = 0;
    final sync = DriverActionSync(
      // بورت مقفول: الإرسال بيفشل بشبكة، فالإجراء يفضل في الطابور.
      ApiClient(baseUrl: 'http://127.0.0.1:1', tokenProvider: () async => null),
      queue,
      uploader: (a) async {
        uploads++;
        return const Success('file-1');
      },
    );

    await sync.enqueueTransition('trip-1', 'delivered', proof: proof());
    final first = await sync.flush();

    expect(uploads, 1);
    expect(first.remaining, 1, reason: 'الإرسال فشل بالشبكة فالإجراء لسه مستني');
    final pending = await queue.pending();
    expect(pending.single.attachment!.confirmed, isTrue);
    expect(pending.single.attachment!.uploadId, 'file-1');

    await sync.flush();
    expect(uploads, 1, reason: 'الصورة ما تترفعش تاني بعد ما اتأكدت');
  });

  test('without an uploader the proof stays queued instead of being lost', () async {
    final queue = OfflineQueue(storage: MemoryQueueStorage());
    final sync = DriverActionSync(
      ApiClient(baseUrl: 'http://127.0.0.1:1', tokenProvider: () async => null),
      queue,
    );

    await sync.enqueueTransition('trip-1', 'delivered', proof: proof());
    final report = await sync.flush();

    expect(report.remaining, 1);
    expect((await queue.pending()).single.attachment!.confirmed, isFalse);
  });

  test('a rejected upload drops the action like any other 4xx', () async {
    final queue = OfflineQueue(storage: MemoryQueueStorage());
    final sync = DriverActionSync(
      ApiClient(baseUrl: 'http://127.0.0.1:1', tokenProvider: () async => null),
      queue,
      uploader: (a) async => const Err(
        ApiException(code: 'file_too_large', message: 'file_too_large', statusCode: 400),
      ),
    );

    await sync.enqueueTransition('trip-1', 'delivered', proof: proof());
    final report = await sync.flush();

    expect(report.remaining, 0);
    expect(report.duplicates, 1);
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
