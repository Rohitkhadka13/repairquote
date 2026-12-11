import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../app/config/app_config.dart';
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
    await appLocator.reset();
  }

  appLocator
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<Dio>(() => createDio(appLocator<AppConfig>()))
    ..registerLazySingleton<SecureStorage>(
      () => secureStorage ?? FlutterSecureStorageAdapter(),
    );
}
