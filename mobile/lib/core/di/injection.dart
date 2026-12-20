import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../app/config/app_config.dart';
import '../../features/auth/data/auth_api_client.dart';
import '../../features/auth/data/auth_interceptor.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/data/auth_token_refresher.dart';
import '../../features/auth/data/auth_token_store.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/auth_session_events.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/catalog/data/catalog_api_client.dart';
import '../../features/catalog/data/catalog_repository_impl.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/notifications/data/notification_api_client.dart';
import '../../features/notifications/data/notification_repository_impl.dart';
import '../../features/notifications/domain/notification_repository.dart';
import '../../features/quotes/data/quote_api_client.dart';
import '../../features/quotes/data/quote_repository_impl.dart';
import '../../features/quotes/domain/quote_repository.dart';
import '../../features/requests/data/image_picker_photo_picker.dart';
import '../../features/requests/data/request_api_client.dart';
import '../../features/requests/data/request_repository_impl.dart';
import '../../features/requests/domain/request_repository.dart';
import '../../features/shop/data/shop_api_client.dart';
import '../../features/shop/data/shop_repository_impl.dart';
import '../../features/shop/domain/shop_repository.dart';
import '../network/dio_factory.dart';
import '../storage/secure_storage.dart';

/// The app's service locator. Widgets should receive dependencies through
/// constructors; this locator is for composition and feature wiring.
final GetIt appLocator = GetIt.instance;

Future<void> configureDependencies({
  required AppConfig config,
  SecureStorage? secureStorage,
}) async {
  if (appLocator.isRegistered<AppConfig>()) {
    if (appLocator.isRegistered<Dio>()) {
      appLocator<Dio>().close(force: true);
    }
    await appLocator.reset();
  }

  final storage = secureStorage ?? FlutterSecureStorageAdapter();
  final tokens = AuthTokenStore(storage: storage);
  final sessionEvents = AuthSessionEvents();

  final apiDio = createDio(config);
  final refreshDio = createDio(config);
  final apiClient = AuthApiClient(dio: apiDio, refreshDio: refreshDio);
  final refresher = AuthTokenRefresher(
    client: apiClient,
    tokens: tokens,
    events: sessionEvents,
  );
  apiDio.interceptors.add(
    AuthInterceptor(
      tokens: tokens,
      refresher: refresher,
      retryRequest: (options) => apiDio.fetch<dynamic>(options),
    ),
  );

  final repository = AuthRepositoryImpl(client: apiClient, tokens: tokens);
  final catalogRepository = CatalogRepositoryImpl(
    client: CatalogApiClient(dio: apiDio),
  );
  final requestRepository = RequestRepositoryImpl(
    client: RequestApiClient(dio: apiDio),
  );
  final shopRepository = ShopRepositoryImpl(client: ShopApiClient(dio: apiDio));
  final quoteRepository = QuoteRepositoryImpl(
    client: QuoteApiClient(dio: apiDio),
  );
  final notificationRepository = NotificationRepositoryImpl(
    client: NotificationApiClient(dio: apiDio),
  );
  final photoPicker = ImagePickerPhotoPicker();

  appLocator
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<SecureStorage>(storage)
    ..registerSingleton<Dio>(apiDio)
    ..registerSingleton<AuthTokenStore>(tokens)
    ..registerSingleton<AuthSessionEvents>(sessionEvents)
    ..registerSingleton<AuthRepository>(repository)
    ..registerSingleton<CatalogRepository>(catalogRepository)
    ..registerSingleton<RequestRepository>(requestRepository)
    ..registerSingleton<ShopRepository>(shopRepository)
    ..registerSingleton<QuoteRepository>(quoteRepository)
    ..registerSingleton<NotificationRepository>(notificationRepository)
    ..registerSingleton<PhotoPicker>(photoPicker)
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(
        repository: appLocator<AuthRepository>(),
        sessionEvents: appLocator<AuthSessionEvents>(),
      ),
    );
}
