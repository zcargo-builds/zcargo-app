import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'offline_queue.dart';

/// تخزين دائم للطابور على الجهاز (Keychain / Keystore).
/// محتواه إجراءات رحلات فقط — لا كلمات سر ولا بيانات دفع.
class SecureQueueStorage implements QueueStorage {
  SecureQueueStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const key = 'zcargo.offline_queue.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<List<Map<String, dynamic>>> read() async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } on FormatException {
      // لو التخزين اتخرب، منعطّلش الشاشة: نبدأ بطابور فاضي.
      return const [];
    }
  }

  @override
  Future<void> write(List<Map<String, dynamic>> items) =>
      _storage.write(key: key, value: jsonEncode(items));
}
