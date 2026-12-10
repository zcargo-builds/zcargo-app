import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zcargo_app/features/client/data/draft_store.dart';
import 'package:get_it/get_it.dart';

import 'package:zcargo_app/core/auth/session_cubit.dart';
import 'package:zcargo_app/core/auth/user_role.dart';
import '../support/demo_fixtures.dart';
import 'package:zcargo_app/core/theme/app_theme.dart';
import 'package:zcargo_app/features/auth/view/login_page.dart';
import 'package:zcargo_app/features/cod/cubit/cod_cubit.dart';
import 'package:zcargo_app/features/cod/view/cod_page.dart';
import 'package:zcargo_app/features/orders/cubit/order_detail_cubit.dart';
import 'package:zcargo_app/features/orders/cubit/orders_cubit.dart';
import 'package:zcargo_app/features/orders/view/order_detail_page.dart';
import 'package:zcargo_app/features/orders/view/orders_page.dart';
import 'package:zcargo_app/features/profile/view/app_guide_page.dart';
import 'package:zcargo_app/features/profile/view/profile_page.dart';
import 'package:zcargo_app/features/trips/cubit/tracking_cubit.dart';
import 'package:zcargo_app/features/trips/view/tracking_page.dart';
import 'package:zcargo_app/features/wallet/cubit/wallet_cubit.dart';
import 'package:zcargo_app/features/wallet/view/wallet_page.dart';
import 'package:zcargo_app/l10n/app_localizations.dart';
import 'package:zcargo_app/core/result/result.dart';
import 'package:zcargo_app/features/client/data/client_repository.dart';
import 'package:zcargo_app/features/client/model/client_models.dart';
import 'package:zcargo_app/features/client/model/intl_lane.dart';
import 'package:zcargo_app/features/client/view/client_home_page.dart';
import 'package:zcargo_app/features/client/view/create_order_page.dart';
import 'package:zcargo_app/features/orders/data/orders_repository.dart';
import 'package:zcargo_app/features/orders/model/order.dart';
import 'package:zcargo_app/features/client/view/notifications_page.dart';
import 'package:zcargo_app/features/client/view/support_page.dart';
import 'package:zcargo_app/features/client/view/addresses_page.dart';
import 'package:zcargo_app/features/profile/view/settings_page.dart';
import 'package:zcargo_app/features/home/view/home_shell.dart';
import 'package:zcargo_app/app.dart';
import 'package:zcargo_app/features/auth/view/auth_widgets.dart';
import 'package:zcargo_app/features/client/view/client_tracking_tab.dart';
import 'package:zcargo_app/features/profile/view/edit_profile_page.dart';
import 'package:zcargo_app/core/theme/tokens.dart';
import 'package:zcargo_app/features/driver/view/driver_widgets.dart';
import 'package:zcargo_app/features/driver/view/driver_trip_detail_page.dart' show fmtWindow;

class _EmptyOrdersRepo implements OrdersRepository {
  @override
  Future<Result<List<Order>>> list({String? status, int? limit}) async =>
      const Success(<Order>[]);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeClientRepo implements ClientRepository {
  @override
  Future<Result<List<SavedAddress>>> addresses() async => const Success([
        SavedAddress(id: 'a1', label: 'المخزن', address: 'برج العرب، الإسكندرية', isDefault: true),
        SavedAddress(id: 'a2', label: 'الفرع', address: 'مدينة نصر، القاهرة'),
      ]);
  @override
  // نفس سعات جدول truck_types في قاعدة البيانات (كجم / م³).
  Future<Result<List<TruckTypeOption>>> truckTypes() async => const Success([
        TruckTypeOption(id: 't0', code: 'quarter', nameAr: 'ربع نقل', maxWeightKg: 1500, maxVolumeM3: 12, sortOrder: 10),
        TruckTypeOption(id: 't1', code: 'jumbo', nameAr: 'جامبو', maxWeightKg: 4000, maxVolumeM3: 25, sortOrder: 20),
        TruckTypeOption(id: 't2', code: 'truck_5t', nameAr: 'نقل 5 طن', maxWeightKg: 5000, maxVolumeM3: 30, sortOrder: 30),
        TruckTypeOption(id: 't3', code: 'truck_10t', nameAr: 'نقل 10 طن', maxWeightKg: 10000, maxVolumeM3: 45, sortOrder: 40),
        TruckTypeOption(id: 't4', code: 'trailer', nameAr: 'تريلا', maxWeightKg: 25000, maxVolumeM3: 90, sortOrder: 50),
      ]);
  @override
  Future<Result<List<IntlLane>>> intlLanes() async => const Success([
        IntlLane(
          id: 'l1',
          laneAr: 'دبي',
          amount: 10000,
          currency: 'USD',
          egpAmount: 540731,
          rateSource: 'cbe_auto',
          rateAgeHours: 3,
          vehicle: IntlLaneVehicle(code: 'trailer', nameAr: 'تريلا', maxWeightKg: 25000, maxVolumeM3: 90),
        ),
        IntlLane(
          id: 'l2',
          laneAr: 'ليبيا طرابلس',
          amount: 30000,
          currency: 'LYD',
          rateMissing: true,
          vehicle: IntlLaneVehicle(code: 'trailer', nameAr: 'تريلا', maxWeightKg: 25000, maxVolumeM3: 90),
        ),
      ]);
  @override
  Future<Result<ClientProfile>> profile() async =>
      const Success(ClientProfile(id: 'u1', fullName: 'عمر'));
  @override
  Future<Result<List<AppNotification>>> notifications() async => Success([
        AppNotification(id: 'n1', title: 'تم تعيين سائق لشحنتك', body: 'الطلب DELTA-2210 في الطريق للاستلام.', channel: 'push', createdAt: DateTime(2026, 12, 5, 19, 40)),
        AppNotification(id: 'n2', title: 'تم تسليم الشحنة', body: 'وصلت شحنة CAI-8891 وتم تأكيد الاستلام.', channel: 'push', readAt: DateTime(2026, 12, 4, 12), createdAt: DateTime(2026, 12, 4, 11, 30)),
      ]);
  @override
  Future<Result<List<SupportTicket>>> tickets() async => const Success(<SupportTicket>[]);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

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
    getIt
      ..registerLazySingleton<SessionCubit>(
        () => DemoSessionCubit(
          role: UserRole.client,
          permissions: const <String>{'finance.read'},
        ),
      )
      ..registerLazySingleton<DraftStore>(() => MemoryDraftStore())
      ..registerLazySingleton<ClientRepository>(() => _FakeClientRepo())
      ..registerLazySingleton<OrdersRepository>(() => DemoOrdersRepository())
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
      ..registerFactory<CodCubit>(() => CodCubit(DemoCodRepository()));
  });

  testWidgets('login', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const LoginPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/01_login.png'));
  });

  // اللقطة دي مش ثابتة: نفس الاختبار بيرسم إطارين مختلفين في نفس التشغيل،
  // فالـgolden بيتكتب ويتقارن على صورتين. متعطّلة لحد ما السبب يتظبط (TODO_FULL).
  testWidgets('orders list', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrdersPage(), session: GetIt.instance<SessionCubit>()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/02_orders.png'));
  });

  testWidgets('order detail', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrderDetailPage(orderId: 'ord-1002')));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03_order_detail.png'));
  });

  testWidgets('order detail scheduled window', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrderDetailPage(orderId: 'ord-1002')));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    // موعد التحميل تحت الطية: بننزل له عشان الدليل يكون صورة مش كود.
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03b_order_detail_scheduled.png'));
  });

  testWidgets('order detail boxes', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const OrderDetailPage(orderId: 'ord-1004')));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    // كارت بيانات الشحنة تحت الطية: بننزل له عشان الدليل يبان في الصورة.
    await tester.drag(find.byType(ListView).first, const Offset(0, -430));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/21_order_detail_boxes.png'));
  });

  testWidgets('tracking tab empty', (tester) async {
    _sizePhone(tester);
    final getIt = GetIt.instance;
    getIt.unregister<OrdersRepository>();
    getIt.registerSingleton<OrdersRepository>(_EmptyOrdersRepo());
    addTearDown(() {
      getIt.unregister<OrdersRepository>();
      getIt.registerSingleton<OrdersRepository>(DemoOrdersRepository());
    });
    await tester.pumpWidget(_app(const ClientTrackingTab()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/20_tracking_empty.png'));
  });

  testWidgets('vehicle suggestion by load', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CreateOrderPage()));
    await tester.pumpAndSettle();
    // الصفحة بتفتح على الكراتين، وبنحوّل للوزن والحجم عشان نجرّب الترشيح.
    await tester.tap(find.text('بالوزن والحجم'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '4500');
    await tester.enterText(fields.at(1), '20');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/23_truck_suggestion.png'));
  });

  testWidgets('overload warning', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CreateOrderPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بالوزن والحجم'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '30000');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/24_overload_warning.png'));
  });

  testWidgets('box dimension limit', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CreateOrderPage()));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '160');
    await tester.enterText(fields.at(1), '60');
    await tester.enterText(fields.at(2), '60');
    await tester.enterText(fields.at(3), '20');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/25_box_dimension_limit.png'));
  });

  testWidgets('box editor', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CreateOrderPage()));
    await tester.pumpAndSettle();
    // الصفحة بتفتح على الكراتين افتراضيًا (زي أرامكس).
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '90');
    await tester.enterText(fields.at(1), '90');
    await tester.enterText(fields.at(2), '90');
    await tester.enterText(fields.at(3), '4');
    await tester.pumpAndSettle();
    // زرار «إضافة كرتونة أخرى» تحت شريط الإرسال الثابت، فبننزل له الأول.
    await tester.drag(find.byType(ListView).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة كرتونة أخرى'));
    await tester.pumpAndSettle();
    // الكرتونة التانية بمقاس مختلف: 50×40×30 وزن 2 كجم وعدد 3.
    final f2 = find.byType(TextField);
    await tester.enterText(f2.at(4), '50');
    await tester.enterText(f2.at(5), '40');
    await tester.enterText(f2.at(6), '30');
    await tester.enterText(f2.at(7), '2');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -160));
    await tester.pumpAndSettle();
    // بنشيل المؤشر من الحقل عشان اللقطة تبان نضيفة من غير علامة الكتابة.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/22_box_editor.png'));
  });

  testWidgets('trip tracking', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const TrackingPage(tripId: 'trip-9001', showTiles: false)));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04_tracking.png'));
  });

  testWidgets('driver map navigation card', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const TrackingPage(
      tripId: 'trip-9001',
      showTiles: false,
      navigation: true,
      overlay: DriverNavInfoCard(
        reference: 'CAI-8891',
        recipientName: 'أحمد المصري',
        recipientPhone: '01000000001',
        address: 'مدينة نصر، القاهرة',
        cargo: 'أثاث منزلي',
        price: 3847.73,
      ),
    )));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04b_driver_nav.png'));
  });

  testWidgets('driver map card shows the scheduled pickup window', (tester) async {
    _sizePhone(tester);
    // نفس المسار اللي الصفحة بتستخدمه: الموعد بيتنسّق بـfmtWindow قبل الكارت.
    final window = fmtWindow(DateTime(2026, 12, 11, 9, 0));
    await tester.pumpWidget(_app(Scaffold(
      backgroundColor: Tokens.surfaceMuted,
      body: Padding(
        padding: const EdgeInsets.all(Tokens.s4),
        child: DriverNavInfoCard(
          reference: 'CAI-8891',
          recipientName: 'أحمد المصري',
          recipientPhone: '01000000001',
          address: 'مدينة نصر، القاهرة',
          cargo: 'أثاث منزلي',
          price: 3847.73,
          window: 'التحميل $window',
        ),
      ),
    )));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04c_driver_nav_window.png'));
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
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/05_profile.png'));
  });

  testWidgets('app guide', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AppGuidePage()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/09_app_guide.png'));
  });

  testWidgets('app guide licences', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AppGuidePage()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/10_app_guide_licences.png'));
  });

  testWidgets('wallet', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const WalletPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/06_wallet.png'));
  });

  testWidgets('cod', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CodPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/07_cod.png'));
  });

  testWidgets('client home', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const ClientHomePage(), session: GetIt.instance<SessionCubit>()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/11_client_home.png'));
  });

  testWidgets('16_settings_driver', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(
      const SettingsPage(),
      session: DemoSessionCubit(role: UserRole.driver),
    ));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/16_settings_driver.png'),
    );
  });

  testWidgets('create order', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const CreateOrderPage()));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/12_create_order.png'));
  });

  for (final c in <(String, Widget Function())>[
    ('18_home_shell', () => const HomeShell()),
    ('19_tracking_tab', () => const ClientTrackingTab()),
    ('13_notifications', () => const NotificationsPage()),
    ('14_support_empty', () => const SupportPage()),
    ('15_addresses', () => const AddressesPage()),
    ('16_settings', () => const SettingsPage()),
    ('17_edit_profile', () => const EditProfilePage()),
  ]) {
    testWidgets(c.$1, (tester) async {
      _sizePhone(tester);
      await tester.pumpWidget(_app(c.$2(), session: GetIt.instance<SessionCubit>()));
      await tester.pumpAndSettle();
      await _precacheImages(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${c.$1}.png'));
    });
  }

  testWidgets('app stays light even when the phone is in dark mode', (tester) async {
    _sizePhone(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const ZCargoApp());
    await tester.pump(const Duration(milliseconds: 300));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.light);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('signup result page', (tester) async {
    _sizePhone(tester);
    await tester.pumpWidget(_app(const AuthResultPage(
      title: 'تم إنشاء حسابك',
      message: 'بعتنا لك رسالة تأكيد على بريدك. افتحها واضغط على الرابط، وبعدها سجّل دخول.',
    )));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/20_signup_result.png'));
  });
}
