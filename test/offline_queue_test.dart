import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/offline/offline_queue.dart';

void main() {
  late OfflineQueue queue;
  late MemoryQueueStorage storage;
  var tick = 0;

  setUp(() {
    tick = 0;
    storage = MemoryQueueStorage();
    queue = OfflineQueue(
      storage: storage,
      clock: () => DateTime(2026, 12, 4, 9, 0, tick++),
    );
  });

  test('queues actions in order with stable idempotency keys', () async {
    final a = await queue.add(method: 'post', path: '/v1/trips/t1/actions', body: {'action': 'load'});
    final b = await queue.add(method: 'post', path: '/v1/trips/t1/actions', body: {'action': 'start'});

    expect(a.method, 'POST');
    expect(a.idempotencyKey, isNotEmpty);
    expect(a.idempotencyKey, isNot(b.idempotencyKey));
    expect((await queue.pending()).map((e) => e.body['action']), ['load', 'start']);
  });

  test('flush removes sent actions and keeps the rest', () async {
    await queue.add(method: 'post', path: '/p', body: {'n': 1});
    await queue.add(method: 'post', path: '/p', body: {'n': 2});

    final report = await queue.flush((a) async => FlushOutcome.sent);

    expect(report.sent, 2);
    expect(report.remaining, 0);
    expect(await queue.length, 0);
  });

  test('stops at the first network failure and keeps the order', () async {
    await queue.add(method: 'post', path: '/p', body: {'n': 1});
    await queue.add(method: 'post', path: '/p', body: {'n': 2});
    await queue.add(method: 'post', path: '/p', body: {'n': 3});

    var calls = 0;
    final report = await queue.flush((a) async {
      calls++;
      return calls == 2 ? FlushOutcome.retryLater : FlushOutcome.sent;
    });

    expect(report.sent, 1);
    expect(report.remaining, 2);
    final left = await queue.pending();
    expect(left.map((e) => e.body['n']), [2, 3]);
  });

  test('a duplicate replay is dropped so the same action never doubles', () async {
    final a = await queue.add(method: 'post', path: '/p', body: {'n': 1}, idempotencyKey: 'k-1');

    final report = await queue.flush((action) async {
      expect(action.idempotencyKey, 'k-1');
      return FlushOutcome.duplicate;
    });

    expect(report.duplicates, 1);
    expect(report.remaining, 0);
    expect(await queue.length, 0);
    expect(a.idempotencyKey, 'k-1');
  });

  test('survives a restart: items come back from storage', () async {
    await queue.add(method: 'patch', path: '/v1/trips/t1/positions', body: {'lat': 31.2, 'lng': 29.9});
    final reopened = OfflineQueue(storage: storage);
    final items = await reopened.pending();
    expect(items.length, 1);
    expect(items.first.body['lat'], 31.2);
  });

  test('skips corrupt rows instead of throwing', () async {
    await storage.write([
      {'id': 'bad'},
      {
        'id': 'q-1',
        'method': 'POST',
        'path': '/p',
        'body': {'n': 9},
        'idempotencyKey': 'k-9',
        'createdAt': DateTime(2026, 12, 4, 9).toIso8601String(),
      },
    ]);
    final items = await queue.pending();
    expect(items.length, 1);
    expect(items.first.id, 'q-1');
  });
}
