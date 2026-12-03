import 'app_config.dart';

/// إعدادات الاتصال. الأولوية: assets/config/app_config.json ثم --dart-define،
/// ولا يوجد أي مفتاح سري في الكود أو الريبو.
class Env {
  const Env._();

  static const String _apiFromBuild = String.fromEnvironment('API_BASE_URL');
  static const String _supabaseUrlFromBuild = String.fromEnvironment('SUPABASE_URL');
  static const String _supabaseAnonFromBuild = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// عنوان الـAPI. القيمة الافتراضية للمحاكي الأندرويدي.
  static String get apiBaseUrl => AppConfig.apiBaseUrl.isNotEmpty
      ? AppConfig.apiBaseUrl
      : (_apiFromBuild.isNotEmpty ? _apiFromBuild : 'http://10.0.2.2:8080');

  /// مشروع Supabase الخاص بـZCargo (وليس مشروع ZSpeed).
  static String get supabaseUrl =>
      AppConfig.supabaseUrl.isNotEmpty ? AppConfig.supabaseUrl : _supabaseUrlFromBuild;

  static String get supabaseAnonKey => AppConfig.supabaseAnonKey.isNotEmpty
      ? AppConfig.supabaseAnonKey
      : _supabaseAnonFromBuild;

  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
