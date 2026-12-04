import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import '../auth/session_cubit.dart';

/// إشعارات الدفع (FCM). بتشتغل لوحدها لما يكون مشروع Firebase متظبط في البناء
/// (google-services.json / GoogleService-Info.plist). من غيره بتقفل بهدوء
/// والتطبيق يكمّل عادي: قائمة الإشعارات داخل التطبيق شغالة في الحالتين.
class PushService {
  PushService(this._api);

  final ApiClient _api;
  StreamSubscription<String>? _refresh;
  String? _token;
  bool _failed = false;

  /// يربط الخدمة بحالة الجلسة: يسجّل الجهاز عند الدخول ويشيله عند الخروج.
  static StreamSubscription<SessionState> attach(SessionCubit session, ApiClient api) {
    final service = PushService(api);
    if (session.state is SessionActive) unawaited(service.register());
    return session.stream.listen((state) {
      if (state is SessionActive) {
        unawaited(service.register());
      } else if (state is SessionSignedOut) {
        unawaited(service.unregister());
      }
    });
  }

  String get _platform => switch (defaultTargetPlatform) {
        TargetPlatform.iOS => 'ios',
        TargetPlatform.android => 'android',
        _ => 'web',
      };

  Future<bool> _ensureFirebase() async {
    if (_failed) return false;
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      return true;
    } catch (_) {
      _failed = true;
      return false;
    }
  }

  Future<void> register() async {
    if (_token != null || !await _ensureFirebase()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token == null) return;
      _token = token;
      await _send(token);
      _refresh ??= messaging.onTokenRefresh.listen((t) {
        _token = t;
        unawaited(_send(t));
      });
    } catch (_) {
      // التسجيل مش شرط لتشغيل التطبيق: بنحاول تاني عند الدخول الجاي.
    }
  }

  Future<void> _send(String token) async {
    await _api.postJson(Endpoints.devices, body: {'token': token, 'platform': _platform});
  }

  Future<void> unregister() async {
    final token = _token;
    _token = null;
    await _refresh?.cancel();
    _refresh = null;
    if (token == null) return;
    await _api.postJson(Endpoints.devicesUnregister, body: {'token': token});
  }
}
