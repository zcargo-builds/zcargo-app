import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// تخزين التوكينات في التخزين الآمن للنظام (Keychain / Keystore).
/// لا تُخزَّن كلمات السر مطلقًا.
class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'zcargo.access_token';
  static const _refreshKey = 'zcargo.refresh_token';

  final FlutterSecureStorage _storage;

  String? _cachedAccess;
  String? _cachedRefresh;

  String? get cachedAccessToken => _cachedAccess;

  Future<String?> readAccessToken() async {
    _cachedAccess ??= await _storage.read(key: _accessKey);
    return _cachedAccess;
  }

  Future<String?> readRefreshToken() async {
    _cachedRefresh ??= await _storage.read(key: _refreshKey);
    return _cachedRefresh;
  }

  Future<void> save({required String accessToken, String? refreshToken}) async {
    _cachedAccess = accessToken;
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      _cachedRefresh = refreshToken;
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
  }

  Future<void> clear() async {
    _cachedAccess = null;
    _cachedRefresh = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
