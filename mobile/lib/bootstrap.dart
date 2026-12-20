import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/catalog/domain/catalog_repository.dart';
import 'features/notifications/domain/notification_repository.dart';
import 'features/quotes/domain/quote_repository.dart';
import 'features/requests/domain/request_repository.dart';
import 'features/shop/domain/shop_repository.dart';

/// Initializes configuration, dependencies, and the widget tree.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  await configureDependencies(config: config);

  final authBloc = appLocator<AuthBloc>();
  authBloc.add(const AuthRestoreRequested());

  runApp(
    RepairQuoteApp(
      authBloc: authBloc,
      catalogRepository: appLocator<CatalogRepository>(),
      requestRepository: appLocator<RequestRepository>(),
      shopRepository: appLocator<ShopRepository>(),
      quoteRepository: appLocator<QuoteRepository>(),
      notificationRepository: appLocator<NotificationRepository>(),
      photoPicker: appLocator<PhotoPicker>(),
    ),
  );
}
