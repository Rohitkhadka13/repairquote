import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/app_spacing.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/catalog/presentation/bloc/catalog_cubit.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/requests/domain/request_repository.dart';
import '../../features/requests/presentation/bloc/request_detail_cubit.dart';
import '../../features/requests/presentation/bloc/request_wizard_cubit.dart';
import '../../features/requests/presentation/pages/request_detail_page.dart';
import '../../features/requests/presentation/pages/request_wizard_page.dart';
import '../../features/requests/presentation/pages/requests_page.dart';
import '../../features/shop/domain/shop_repository.dart';
import '../../features/shop/presentation/bloc/shop_inbox_cubit.dart';
import '../../features/shop/presentation/bloc/shop_request_detail_cubit.dart';
import '../../features/shop/presentation/pages/shop_edit_page.dart';
import '../../features/shop/presentation/pages/shop_inbox_page.dart';
import '../../features/shop/presentation/pages/shop_page.dart';
import '../../features/shop/presentation/pages/shop_request_detail_page.dart';
import '../../l10n/generated/app_localizations.dart';

/// Central route paths. Paths and names are added only when a screen exists.
abstract final class RoutePaths {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String requests = '/requests';
  static const String requestNew = '/requests/new';
  static const String requestDetail = '/requests/:id';
  static const String shop = '/shop';
  static const String shopEdit = '/shop/edit';
  static const String shopInbox = '/shop/inbox';
  static const String shopRequestDetail = '/shop/requests/:id';
}

abstract final class RouteNames {
  static const String splash = 'splash';
  static const String welcome = 'welcome';
  static const String login = 'login';
  static const String register = 'register';
  static const String home = 'home';
  static const String requests = 'requests';
  static const String requestNew = 'requestNew';
  static const String requestDetail = 'requestDetail';
  static const String shop = 'shop';
  static const String shopEdit = 'shopEdit';
  static const String shopInbox = 'shopInbox';
  static const String shopRequestDetail = 'shopRequestDetail';
}

GoRouter createAppRouter({
  required AuthBloc authBloc,
  required CatalogRepository catalogRepository,
  required RequestRepository requestRepository,
  required ShopRepository shopRepository,
  required PhotoPicker photoPicker,
}) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    redirect: (context, state) {
      final status = authBloc.state.status;
      final location = state.matchedLocation;
      final onSplash = location == RoutePaths.splash;
      final onWelcome = location == RoutePaths.welcome;
      final onAuthScreen =
          location == RoutePaths.login || location == RoutePaths.register;
      final onProtectedScreen =
          location == RoutePaths.home ||
          location == RoutePaths.requests ||
          location.startsWith('${RoutePaths.requests}/') ||
          location == RoutePaths.shop ||
          location.startsWith('${RoutePaths.shop}/');

      if (status == AuthStatus.restoring) {
        return onSplash ? null : RoutePaths.splash;
      }

      if (status == AuthStatus.authenticated) {
        if (onSplash || onWelcome || onAuthScreen) {
          return RoutePaths.home;
        }
        return null;
      }

      if (onSplash) {
        return RoutePaths.welcome;
      }
      if (onProtectedScreen) {
        return RoutePaths.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: RoutePaths.requestNew,
        name: RouteNames.requestNew,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<CatalogCubit>(
              create: (_) =>
                  CatalogCubit(repository: catalogRepository)..load(),
            ),
            BlocProvider<RequestWizardCubit>(
              create: (_) => RequestWizardCubit(
                repository: requestRepository,
                photoPicker: photoPicker,
                clientRequestId: const Uuid().v4(),
              ),
            ),
          ],
          child: RequestWizardPage(
            repository: requestRepository,
            draftId: state.uri.queryParameters['draftId'],
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.requestDetail,
        name: RouteNames.requestDetail,
        builder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          return BlocProvider<RequestDetailCubit>(
            create: (_) => RequestDetailCubit(repository: requestRepository),
            child: RequestDetailPage(
              requestId: requestId,
              repository: requestRepository,
            ),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.requests,
        name: RouteNames.requests,
        builder: (context, state) => const RequestsPage(),
      ),
      GoRoute(
        path: RoutePaths.shop,
        name: RouteNames.shop,
        builder: (context, state) =>
            ShopPage(catalogRepository: catalogRepository),
      ),
      GoRoute(
        path: RoutePaths.shopEdit,
        name: RouteNames.shopEdit,
        builder: (context, state) =>
            ShopEditPage(catalogRepository: catalogRepository),
      ),
      GoRoute(
        path: RoutePaths.shopInbox,
        name: RouteNames.shopInbox,
        builder: (context, state) => BlocProvider<ShopInboxCubit>(
          create: (_) => ShopInboxCubit(repository: shopRepository),
          child: const ShopInboxPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.shopRequestDetail,
        name: RouteNames.shopRequestDetail,
        builder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          return BlocProvider<ShopRequestDetailCubit>(
            create: (_) => ShopRequestDetailCubit(repository: shopRepository),
            child: ShopRequestDetailPage(
              requestId: requestId,
              repository: shopRepository,
            ),
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      final textTheme = Theme.of(context).textTheme;

      return Scaffold(
        appBar: AppBar(title: Text(l10n.appName)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.notFoundTitle,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.notFoundBody, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    },
  );
}
