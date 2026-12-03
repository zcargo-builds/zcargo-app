import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/api/api_client.dart';
import 'package:zcargo_app/core/location/location_source.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/driver/cubit/driver_trips_cubit.dart';
import 'package:zcargo_app/features/driver/cubit/location_sharing_cubit.dart';
import 'package:zcargo_app/features/driver/data/driver_access.dart';
import 'support/fake_driver_repository.dart';
import 'package:zcargo_app/features/driver/data/driver_cod_repository.dart';
import 'package:zcargo_app/features/driver/view/driver_sheets.dart';
import 'package:zcargo_app/features/driver/view/driver_trip_detail_page.dart';
import 'package:zcargo_app/features/driver/view/driver_trips_page.dart';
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

Widget _app(Widget home) {
  final content = home;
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

Future<void> _precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

void _sizePhone(WidgetTester tester, {double h = 844}) {
  tester.view.physicalSize = Size(390, h);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

DriverTripsCubit _cubit({FakeDriverRepository? repo}) =>
    DriverTripsCubit(repo ?? FakeDriverRepository())..load();

Widget _detail(DriverTripsCubit c, String id) => _app(
      BlocProvider<DriverTripsCubit>.value(value: c, child: DriverTripDetailPage(tripId: id)),
    );

class _DeniedLocation implements LocationSource {
  const _DeniedLocation();
  @override
  Future<LocationPermissionState> ensurePermission() async => LocationPermissionState.denied;
  @override
  Future<LocationFix?> current() async => null;
  @override
  Future<void> openSettings() async {}

  @override
  Stream<LocationFix> positions() => const Stream<LocationFix>.empty();
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    final getIt = GetIt.instance;
    await getIt.reset();
    getIt
      ..registerSingleton<DriverCodRepository>(FakeDriverRepository())
      ..registerSingleton<DriverAccessChecker>(FakeDriverAccess('driver'))
      ..registerFactory<LocationSharingCubit>(
        () => LocationSharingCubit(
          api: ApiClient(baseUrl: 'http://x', tokenProvider: () async => 't'),
          source: const _DeniedLocation(),
        ),
      );
  });

  void register(FakeDriverRepository repo) {
    final getIt = GetIt.instance;
    if (getIt.isRegistered<DriverTripsCubit>()) getIt.unregister<DriverTripsCubit>();
    getIt.registerFactory<DriverTripsCubit>(() => DriverTripsCubit(repo));
  }

  testWidgets('driver trips list', (tester) async {
    _sizePhone(tester, h: 1500);
    register(FakeDriverRepository());
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d1_trips.png'));
  });

  testWidgets('driver trips empty', (tester) async {
    _sizePhone(tester);
    register(FakeDriverRepository(seed: const []));
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d2_trips_empty.png'));
  });

  testWidgets('driver trips load error', (tester) async {
    _sizePhone(tester);
    register(FakeDriverRepository(failLoad: true));
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d3_trips_error.png'));
  });

  testWidgets('driver trip detail in transit', (tester) async {
    _sizePhone(tester, h: 1150);
    final c = _cubit();
    await tester.pumpWidget(_detail(c, 'trip-9001'));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d4_detail_in_transit.png'));
  });

  testWidgets('driver trip detail failed (closed strip)', (tester) async {
    _sizePhone(tester);
    final c = _cubit();
    await tester.pumpWidget(_detail(c, 'trip-8975'));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d5_detail_failed.png'));
  });

  testWidgets('driver trip detail delivered with cash to collect', (tester) async {
    _sizePhone(tester, h: 1150);
    final c = _cubit();
    await tester.pumpWidget(_detail(c, 'trip-8988'));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d8_detail_cod.png'));
  });

  testWidgets('delivery proof sheet', (tester) async {
    _sizePhone(tester);
    final c = _cubit();
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showDeliveryProofSheet(context, reference: 'DELTA-2210'),
            child: const Text('open'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'أحمد سمير');
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d6_proof_sheet.png'));
    await c.close();
  });

  testWidgets('cod collect sheet with shortfall', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showCodCollectSheet(context, expected: 1480, reference: 'DELTA-2210'),
            child: const Text('open'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1400');
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d7_cod_sheet.png'));
  });

  testWidgets('a non-driver role never reaches the trips screen or the trips API', (tester) async {
    _sizePhone(tester);
    final getIt = GetIt.instance;
    getIt.unregister<DriverAccessChecker>();
    getIt.registerSingleton<DriverAccessChecker>(FakeDriverAccess('client'));
    var tripsRequested = false;
    if (getIt.isRegistered<DriverTripsCubit>()) getIt.unregister<DriverTripsCubit>();
    getIt.registerFactory<DriverTripsCubit>(() {
      tripsRequested = true;
      return DriverTripsCubit(FakeDriverRepository());
    });
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    expect(find.text('هذه الشاشة للسائقين فقط'), findsOneWidget);
    expect(tripsRequested, isFalse);
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/d9_not_driver.png'));
    getIt.unregister<DriverAccessChecker>();
    getIt.registerSingleton<DriverAccessChecker>(FakeDriverAccess('driver'));
  });

  testWidgets('a failed role check shows retry and does not open the screen', (tester) async {
    _sizePhone(tester);
    final getIt = GetIt.instance;
    getIt.unregister<DriverAccessChecker>();
    getIt.registerSingleton<DriverAccessChecker>(FakeDriverAccess('driver', fail: true));
    await tester.pumpWidget(_app(const DriverTripsPage()));
    await tester.pumpAndSettle();
    expect(find.text('تعذّر التحقق من حسابك'), findsOneWidget);
    expect(find.text('رحلاتي'), findsNothing);
    getIt.unregister<DriverAccessChecker>();
    getIt.registerSingleton<DriverAccessChecker>(FakeDriverAccess('driver'));
  });

  testWidgets('advancing a trip moves it to the next stage', (tester) async {
    _sizePhone(tester, h: 1150);
    final c = _cubit();
    await tester.pumpWidget(_detail(c, 'trip-9002'));
    await tester.pumpAndSettle();
    expect(find.text('قبول الرحلة والتحرك'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'قبول الرحلة والتحرك'));
    await tester.pumpAndSettle();
    expect(c.state.byId('trip-9002')!.status, 'driver_en_route');
    expect(find.widgetWithText(FilledButton, 'وصلت نقطة الاستلام'), findsOneWidget);
  });
}
