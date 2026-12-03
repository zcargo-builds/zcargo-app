/// إعدادات الاتصال. كل القيم تُمرَّر وقت البناء عبر --dart-define،
/// ولا يوجد أي مفتاح سري في الكود أو الريبو.
class Env {
  const Env._();

  /// عنوان الـAPI الحي (Node/Fastify). القيمة الافتراضية للمحاكي الأندرويدي.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  /// مشروع Supabase الخاص بـZCargo (وليس مشروع ZSpeed).
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
