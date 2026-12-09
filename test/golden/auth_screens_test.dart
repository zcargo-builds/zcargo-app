import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import '../support/demo_fixtures.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/auth/view/forgot_password_page.dart';
import 'package:zcargo_app/features/auth/view/login_page.dart';
import 'package:zcargo_app/features/auth/view/partner_signup_page.dart';
import 'package:zcargo_app/features/auth/view/signup_page.dart';
import 'package:zcargo_app/features/splash/view/offline_start_page.dart';
import 'package:zcargo_app/features/splash/view/splash_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';

const String _fontFamily = 'Cairo';
const String _fontAsset = 'assets/fonts/Cairo-Variable.ttf';
const String _iconPath =
    '/tmp/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

Future<void> _loadFonts() async {
  // خط التطبيق نفسه (Cairo) من الأصول، حتى تكون الصور مطابقة لما يراه المستخدم.
  final cairo = await rootBundle.load(_fontAsset);
  final loader = FontLoader(_fontFamily)..addFont(Future<ByteData>.value(cairo));
  await loader.load();

  final icons = File(_iconPath);
  if (!icons.existsSync()) return;
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync()))));
  await iconLoader.load();
}

Widget _app(Widget home, {SessionCubit? session}) {
  final content = session == null
      ? home
      : BlocProvider<SessionCubit>.value(value: session, child: home);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.light,
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: content,
  );
}

void _sizePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}


/// يفكّ ترميز الصور قبل التصوير؛ بدونها تُرسم الصور بيضاء في golden tests.
Future<void> _precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final widget = element.widget as Image;
      await precacheImage(widget.image, element);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    final getIt = GetIt.instance;
    await getIt.reset();
    getIt.registerLazySingleton<SessionCubit>(
      () => DemoSessionCubit(role: UserRole.client),
    );
  });

  Future<void> shot(WidgetTester tester, String name) async {
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('splash', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const SplashPage()));
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pump(const Duration(milliseconds: 1000));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/a0_splash.png'));
  });

  testWidgets('login', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const LoginPage()));
    await tester.pumpAndSettle();
    await shot(tester, 'a1_login');
  });

  testWidgets('client signup steps', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const SignupPage()));
    await tester.pumpAndSettle();
    await shot(tester, 'a2_signup_1');
    await tester.enterText(find.byType(TextFormField).at(0), 'عمر السيد');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await shot(tester, 'a3_signup_2');
  });

  testWidgets('partner signup steps', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const PartnerSignupPage()));
    await tester.pumpAndSettle();
    await shot(tester, 'a4_partner_1');
    await tester.enterText(find.byType(TextFormField).at(0), 'محمود فتحي');
    await tester.enterText(find.byType(TextFormField).at(1), '01012345678');
    await tester.enterText(find.byType(TextFormField).at(2), 'm@example.com');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await shot(tester, 'a5_partner_2');
    await tester.enterText(find.byType(TextFormField).at(0), 'أ ب ج 1234');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await shot(tester, 'a6_partner_docs');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await shot(tester, 'a6_partner_3');
  });

  testWidgets('offline start', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OfflineStartPage()));
    await tester.pumpAndSettle();
    await shot(tester, 'a7_offline_start');
  });

  testWidgets('forgot password', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const ForgotPasswordPage()));
    await tester.pumpAndSettle();
    await shot(tester, 'a7_forgot');
  });
}
