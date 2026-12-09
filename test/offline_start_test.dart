import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zcargo_app/core/auth/auth_repository.dart';
import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/token_store.dart';
import 'package:zcargo_app/core/config/app_config.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/splash/view/offline_start_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';

class _MemoryTokens extends TokenStore {
  _MemoryTokens({this.access, this.refresh});
  final String? access;
  final String? refresh;
  @override
  Future<String?> readAccessToken() async => access;
  @override
  Future<String?> readRefreshToken() async => refresh;
}

class _RestoreAuth extends AuthRepository {
  _RestoreAuth(this.behaviour) : super(tokens: _MemoryTokens());
  final Future<AuthSession?> Function() behaviour;
  @override
  Future<AuthSession?> restore() => behaviour();
}

class _CountingCubit extends SessionCubit {
  _CountingCubit()
      : super(
          auth: _RestoreAuth(() async => throw const AuthOfflineException()),
          tokens: _MemoryTokens(),
        );
  int boots = 0;
  @override
  Future<void> bootstrap() async {
    boots++;
    await super.bootstrap();
  }
}

class _FailingAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      error: 'SocketException: Failed host lookup',
    );
  }
}

class _RejectingAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      ResponseBody.fromString(
        '{"error":"invalid_grant"}',
        400,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
}

String _jwt(Map<String, dynamic> payload) {
  String seg(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${seg(<String, dynamic>{'alg': 'none', 'typ': 'JWT'})}.${seg(payload)}.sig';
}

String get _expiredToken => _jwt(<String, dynamic>{
      'sub': '11111111-1111-1111-1111-111111111111',
      'email': 'zc.test.client@example.com',
      'exp': DateTime.now().subtract(const Duration(minutes: 5)).millisecondsSinceEpoch ~/ 1000,
    });

void main() {
  late String oldUrl;
  late String oldKey;

  setUp(() {
    oldUrl = AppConfig.supabaseUrl;
    oldKey = AppConfig.supabaseAnonKey;
    AppConfig.supabaseUrl = 'https://example.supabase.co';
    AppConfig.supabaseAnonKey = 'anon';
  });

  tearDown(() {
    AppConfig.supabaseUrl = oldUrl;
    AppConfig.supabaseAnonKey = oldKey;
  });

  test('غياب الشبكة أثناء تجديد التوكين ليس خروجاً', () async {
    final dio = Dio()..httpClientAdapter = _FailingAdapter();
    final repo = AuthRepository(
      tokens: _MemoryTokens(access: _expiredToken, refresh: 'r'),
      dio: dio,
    );
    await expectLater(repo.restore(), throwsA(isA<AuthOfflineException>()));
  });

  test('رفض الخادم للتوكين يعني خروجاً حقيقياً', () async {
    final dio = Dio()..httpClientAdapter = _RejectingAdapter();
    final repo = AuthRepository(
      tokens: _MemoryTokens(access: _expiredToken, refresh: 'r'),
      dio: dio,
    );
    expect(await repo.restore(), isNull);
  });

  test('bootstrap يعرض حالة «بلا إنترنت» ويحفظ الجلسة', () async {
    final cubit = SessionCubit(
      auth: _RestoreAuth(() async => throw const AuthOfflineException()),
      tokens: _MemoryTokens(),
    );
    await cubit.bootstrap();
    expect(cubit.state, isA<SessionOffline>());
    await cubit.close();
  });

  test('bootstrap بلا جلسة محفوظة يعرض شاشة الدخول', () async {
    final cubit = SessionCubit(
      auth: _RestoreAuth(() async => null),
      tokens: _MemoryTokens(),
    );
    await cubit.bootstrap();
    expect(cubit.state, isA<SessionSignedOut>());
    await cubit.close();
  });

  testWidgets('شاشة بلا إنترنت فيها إعادة المحاولة وتعيد فحص الجلسة', (tester) async {
    final cubit = _CountingCubit();
    await cubit.bootstrap();
    await tester.pumpWidget(
      BlocProvider<SessionCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light,
          home: const OfflineStartPage(),
        ),
      ),
    );
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(cubit.boots, 1);
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    expect(cubit.boots, 2);
    await cubit.close();
  });
}
