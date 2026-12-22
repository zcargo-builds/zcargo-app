import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// لغة الواجهة المحفوظة محليًا، مع تبديل فوري لـ MaterialApp.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        super(const Locale('ar'));

  static const _key = 'zcargo.app_locale';

  final FlutterSecureStorage _storage;

  bool get isArabic => state.languageCode == 'ar';
  bool get isEnglish => state.languageCode == 'en';

  Future<void> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == 'en' || raw == 'ar') {
      emit(Locale(raw!));
    }
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode;
    if (code != 'ar' && code != 'en') return;
    if (state.languageCode == code) return;
    await _storage.write(key: _key, value: code);
    emit(Locale(code));
  }
}
