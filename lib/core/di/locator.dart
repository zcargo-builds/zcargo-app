import 'package:get_it/get_it.dart';

import '../api/api_client.dart';
import '../auth/auth_repository.dart';
import '../auth/session_cubit.dart';
import '../auth/token_store.dart';
import '../config/env.dart';
import '../../features/orders/cubit/order_detail_cubit.dart';
import '../../features/orders/cubit/orders_cubit.dart';
import '../../features/orders/data/orders_repository.dart';
import '../../features/trips/cubit/tracking_cubit.dart';
import '../../features/trips/data/tracking_repository.dart';

final GetIt locator = GetIt.instance;

/// ربط التبعيات: كل شيء يُبنى مرة واحدة عند الإقلاع.
Future<void> setupLocator() async {
  locator
    ..registerLazySingleton<TokenStore>(TokenStore.new)
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(tokens: locator<TokenStore>()),
    )
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        baseUrl: Env.apiBaseUrl,
        tokenProvider: () => locator<TokenStore>().readAccessToken(),
        onUnauthorized: () => locator<AuthRepository>().refreshSession(),
      ),
    )
    ..registerLazySingleton<OrdersRepository>(
      () => ApiOrdersRepository(locator<ApiClient>()),
    )
    ..registerLazySingleton<TrackingRepository>(
      () => ApiTrackingRepository(locator<ApiClient>()),
    )
    ..registerLazySingleton<SessionCubit>(
      () => SessionCubit(
        auth: locator<AuthRepository>(),
        tokens: locator<TokenStore>(),
      ),
    )
    ..registerFactory<OrdersCubit>(() => OrdersCubit(locator<OrdersRepository>()))
    ..registerFactoryParam<OrderDetailCubit, String, void>(
      (orderId, _) => OrderDetailCubit(locator<OrdersRepository>(), orderId),
    )
    ..registerFactoryParam<TrackingCubit, String, void>(
      (tripId, _) => TrackingCubit(locator<TrackingRepository>(), tripId),
    );

  await locator<SessionCubit>().bootstrap();
}
