import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/catalog/presentation/bloc/catalog_cubit.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../l10n/generated/app_localizations.dart';

/// Central route paths. Paths and names are added only when a screen exists.
abstract final class RoutePaths {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String catalog = '/catalog';
}

abstract final class RouteNames {
  static const String splash = 'splash';
  static const String welcome = 'welcome';
  static const String login = 'login';
  static const String register = 'register';
  static const String home = 'home';
  static const String catalog = 'catalog';
}

GoRouter createAppRouter({
  required AuthBloc authBloc,
  required CatalogRepository catalogRepository,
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
      if (location == RoutePaths.home || location == RoutePaths.catalog) {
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
        path: RoutePaths.catalog,
        name: RouteNames.catalog,
        builder: (context, state) => BlocProvider<CatalogCubit>(
          create: (_) => CatalogCubit(repository: catalogRepository)..load(),
          child: const CatalogPage(),
        ),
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
