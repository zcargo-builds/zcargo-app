import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import 'package:zcargo_app/core/demo/demo_data.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/auth/view/login_page.dart';
import 'package:zcargo_app/features/cod/cubit/cod_cubit.dart';
import 'package:zcargo_app/features/cod/view/cod_page.dart';
import 'package:zcargo_app/features/driver/cubit/driver_trips_cubit.dart';
import 'package:zcargo_app/features/driver/view/driver_trips_page.dart';
import 'package:zcargo_app/features/orders/cubit/order_detail_cubit.dart';
import 'package:zcargo_app/features/orders/cubit/orders_cubit.dart';
import 'package:zcargo_app/features/orders/view/order_detail_page.dart';
import 'package:zcargo_app/features/orders/view/orders_page.dart';
import 'package:zcargo_app/features/profile/view/profile_page.dart';
import 'package:zcargo_app/features/trips/cubit/tracking_cubit.dart';
import 'package:zcargo_app/features/trips/view/tracking_page.dart';
import 'package:zcargo_app/features/wallet/cubit/wallet_cubit.dart';
import 'package:zcargo_app/features/wallet/view/wallet_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';

const String _fontFamily = 'NotoArabic';
const String _fontPath = '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf';
const String _latinFamily = 'DejaVuSans';
const String _latinPath = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
const String _iconPath =
    '/tmp/flutter-sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

Future<void> _loadArabicFont() async {
  final file = File(_fontPath);
  if (!file.existsSync()) return;
  final bytes = file.readAsBytesSync();
  final loader = FontLoader(_fontFamily)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(bytes))));
  await loader.load();

  final latin = File(_latinPath);
  if (!latin.existsSync()) return;
  final latinLoader = FontLoader(_latinFamily)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(latin.readAsBytesSync()))));
  await latinLoader.load();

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
    theme: AppTheme.light.copyWith(
      textTheme: AppTheme.light.textTheme.apply(
        fontFamily: _fontFamily,
        fontFamilyFallback: const <String>[_latinFamily],
      ),
    ),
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

void main() {
  setUpAll(() async {
    await _loadArabicFont();
    final getIt = GetIt.instance;
    await getIt.reset();
    getIt
      ..registerLazySingleton<SessionCubit>(
        () => DemoSessionCubit(
          role: UserRole.client,
          permissions: const <String>{'finance.read'},
        ),
      )
      ..registerFactory<OrdersCubit>(() => OrdersCubit(DemoOrdersRepository()))
      ..registerFactoryParam<OrderDetailCubit, String, void>(
        (id, _) => OrderDetailCubit(DemoOrdersRepository(), id),
      )
      ..registerFactoryParam<TrackingCubit, String, void>(
        (id, _) => TrackingCubit(
          DemoTrackingRepository(),
          id,
          clock: () => DateTime(2026, 12, 3, 20, 10),
        ),
      )
      ..registerFactory<WalletCubit>(() => WalletCubit(DemoWalletRepository()))
      ..registerFactory<CodCubit>(() => CodCubit(DemoCodRepository()))
      ..registerFactory<DriverTripsCubit>(() => DriverTripsCubit(DemoDriverRepository()));
  });

  testWidgets('login', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const LoginPage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/01_login.png'));
  });

  testWidgets('orders list', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrdersPage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/02_orders.png'));
  });

  testWidgets('order detail', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrderDetailPage(orderId: 'ord-1002')));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03_order_detail.png'));
  });

  testWidgets('trip tracking', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const TrackingPage(tripId: 'trip-9001', showTiles: false)));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04_tracking.png'));
  });

  testWidgets('profile', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(
      const ProfilePage(),
      session: DemoSessionCubit(
        role: UserRole.companyAdmin,
        permissions: const <String>{'finance.read', 'finance.write', 'dispatch.write'},
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/05_profile.png'));
  });

  testWidgets('wallet', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const WalletPage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/06_wallet.png'));
  });

  testWidgets('cod', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CodPage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/07_cod.png'));
  });

  testWidgets('driver trips', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/08_driver_trips.png'));
  });
}
