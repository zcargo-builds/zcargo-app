import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/core/offline/offline_queue.dart';
import 'package:zcargo_app/core/offline/secure_queue_storage.dart';

/// بديل في الذاكرة لتخزين النظام الآمن (Keychain/Keystore) في الاختبار.
class _FakeSecure implements FlutterSecureStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async =>
      data[key];

  @override
  Future<void> write({required String key, required String? value, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('round-trips queued actions through secure storage', () async {
    final secure = _FakeSecure();
    final storage = SecureQueueStorage(storage: secure);
    final queue = OfflineQueue(storage: storage);

    await queue.add(method: 'POST', path: '/v1/trips/t1/transition', body: {'to': 'loaded'});
    final reopened = OfflineQueue(storage: SecureQueueStorage(storage: secure));
    final items = await reopened.pending();

    expect(items.length, 1);
    expect(items.first.body['to'], 'loaded');
    expect(secure.data[SecureQueueStorage.key], contains('loaded'));
  });

  test('a corrupted store reads as an empty queue instead of throwing', () async {
    final secure = _FakeSecure()..data[SecureQueueStorage.key] = '{not json';
    final storage = SecureQueueStorage(storage: secure);
    expect(await storage.read(), isEmpty);
  });
}
