import 'dart:convert';

/// قراءة مطالبات الـJWT محليًا (بدون تحقق من التوقيع — التحقق مسؤولية الخادم).
class JwtClaims {
  const JwtClaims(this.raw);

  final Map<String, dynamic> raw;

  static JwtClaims? parse(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final map = jsonDecode(payload);
      if (map is Map<String, dynamic>) return JwtClaims(map);
      if (map is Map) return JwtClaims(Map<String, dynamic>.from(map));
      return null;
    } on FormatException {
      return null;
    }
  }

  String? get subject => raw['sub'] as String?;

  String? get email => raw['email'] as String?;

  String? get apiRole {
    final appMeta = raw['app_metadata'];
    final userMeta = raw['user_metadata'];
    final candidates = <Object?>[
      raw['user_role'],
      if (appMeta is Map) appMeta['user_role'],
      if (appMeta is Map) appMeta['role'],
      if (userMeta is Map) userMeta['role'],
    ];
    for (final c in candidates) {
      if (c is String && c.isNotEmpty) return c;
    }
    return null;
  }

  String? get companyId {
    final appMeta = raw['app_metadata'];
    final userMeta = raw['user_metadata'];
    final candidates = <Object?>[
      raw['company_id'],
      if (appMeta is Map) appMeta['company_id'],
      if (userMeta is Map) userMeta['company_id'],
    ];
    for (final c in candidates) {
      if (c is String && c.isNotEmpty) return c;
    }
    return null;
  }

  DateTime? get expiresAt {
    final exp = raw['exp'];
    if (exp is int) return DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
    if (exp is num) return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
    return null;
  }
}
