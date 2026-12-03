import 'dart:convert';

import 'package:flutter/services.dart';

/// إعدادات التشغيل من ملف واحد: assets/config/app_config.json
///
/// القيمة الفارغة تعني «استخدم ما جاء وقت البناء عبر --dart-define».
/// هذا الملف هو المكان الوحيد الذي يتغيّر عند الانتقال من API محلي إلى المنشور.
class AppConfig {
  const AppConfig._();

  static const String assetPath = 'assets/config/app_config.json';

  static String apiBaseUrl = '';
  static String supabaseUrl = '';
  static String supabaseAnonKey = '';

  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      if (raw.trim().isEmpty) return;
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return;
      apiBaseUrl = _str(json['apiBaseUrl']);
      supabaseUrl = _str(json['supabaseUrl']);
      supabaseAnonKey = _str(json['supabaseAnonKey']);
    } catch (_) {
      // لا ملف أو ملف تالف: نكمل بقيم البناء.
    }
  }

  static String _str(Object? value) => value is String ? value.trim() : '';
}
