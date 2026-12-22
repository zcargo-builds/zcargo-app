import 'package:get_it/get_it.dart';

import '../api/api_client.dart';
import '../api/uploads_api.dart';
import '../api/sse_client.dart';
import '../auth/auth_repository.dart';
import '../auth/session_cubit.dart';
import '../auth/token_store.dart';
import '../config/env.dart';
import '../l10n/locale_cubit.dart';
import '../../features/orders/cubit/order_detail_cubit.dart';
import '../../features/orders/cubit/orders_cubit.dart';
import '../../features/orders/data/orders_repository.dart';
import '../../features/cod/cubit/cod_cubit.dart';
import '../../features/cod/data/cod_repository.dart';
import '../../features/driver/cubit/driver_trips_cubit.dart';
import '../../features/driver/cubit/location_sharing_cubit.dart';
import '../../features/client/data/client_repository.dart';
import '../../features/client/data/draft_store.dart';
import '../../features/driver/data/driver_repository.dart';
import '../location/location_source.dart';
import '../../features/trips/cubit/tracking_cubit.dart';
import '../../features/wallet/cubit/wallet_cubit.dart';
import '../../features/wallet/data/wallet_repository.dart';
import '../../features/trips/data/tracking_repository.dart';
import '../offline/offline_queue.dart';
import '../offline/secure_queue_storage.dart';

final GetIt locator = GetIt.instance;

/// ربط التبعيات: كل شيء يُبنى مرة واحدة عند الإقلاع.
Future<void> setupLocator() async {
  locator
    ..registerLazySingleton<TokenStore>(TokenStore.new)
    ..registerLazySingleton<LocaleCubit>(LocaleCubit.new)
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
    ..registerLazySingleton<UploadsApi>(
      () => UploadsApi(locator<ApiClient>()),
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
        api: locator<ApiClient>(),
      ),
    )
    ..registerLazySingleton<WalletRepository>(
      () => ApiWalletRepository(locator<ApiClient>()),
    )
    ..registerLazySingleton<CodRepository>(
      () => ApiCodRepository(locator<ApiClient>()),
    )
    ..registerLazySingleton<DriverRepository>(
      () => ApiDriverRepository(locator<ApiClient>()),
    )
    ..registerLazySingleton<ClientRepository>(() => ClientRepository(locator<ApiClient>()))
    ..registerLazySingleton<DraftStore>(SecureDraftStore.new)
    ..registerFactory<OrdersCubit>(() => OrdersCubit(locator<OrdersRepository>()))
    ..registerFactory<WalletCubit>(() => WalletCubit(locator<WalletRepository>()))
    ..registerFactory<CodCubit>(() => CodCubit(locator<CodRepository>()))
    ..registerFactory<DriverTripsCubit>(() => DriverTripsCubit(locator<DriverRepository>()))
    ..registerFactory<LocationSharingCubit>(
      () => LocationSharingCubit(
        api: locator<ApiClient>(),
        source: const GeolocatorSource(),
        queue: OfflineQueue(storage: SecureQueueStorage()),
      ),
    )
    ..registerFactoryParam<OrderDetailCubit, String, void>(
      (orderId, _) => OrderDetailCubit(locator<OrdersRepository>(), orderId),
    )
    ..registerFactoryParam<TrackingCubit, String, void>(
      (tripId, _) => TrackingCubit(
        locator<TrackingRepository>(),
        tripId,
        sse: SseClient(),
        tokenProvider: () => locator<TokenStore>().readAccessToken(),
      ),
    );

  await Future.wait<void>([
    locator<LocaleCubit>().load(),
    locator<SessionCubit>().bootstrap(),
  ]);
}
