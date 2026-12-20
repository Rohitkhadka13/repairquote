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
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/quotes/domain/quote_repository.dart';
import '../../features/quotes/presentation/bloc/quote_detail_cubit.dart';
import '../../features/quotes/presentation/bloc/request_quotes_cubit.dart';
import '../../features/quotes/presentation/bloc/shop_quote_detail_cubit.dart';
import '../../features/quotes/presentation/bloc/shop_quote_form_cubit.dart';
import '../../features/quotes/presentation/bloc/shop_quotes_cubit.dart';
import '../../features/quotes/presentation/pages/quote_detail_page.dart';
import '../../features/quotes/presentation/pages/request_quotes_page.dart';
import '../../features/quotes/presentation/pages/shop_quote_detail_page.dart';
import '../../features/quotes/presentation/pages/shop_quote_form_page.dart';
import '../../features/quotes/presentation/pages/shop_quotes_page.dart';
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
  static const String requestQuotes = '/requests/:id/quotes';
  static const String requestDetail = '/requests/:id';
  static const String quoteDetail = '/quotes/:id';
  static const String notifications = '/notifications';
  static const String shop = '/shop';
  static const String shopEdit = '/shop/edit';
  static const String shopInbox = '/shop/inbox';
  static const String shopQuotes = '/shop/quotes';
  static const String shopQuoteDetail = '/shop/quotes/:id';
  static const String shopQuoteRevise = '/shop/quotes/:id/revise';
  static const String shopQuoteNew = '/shop/requests/:id/quote';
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
  static const String requestQuotes = 'requestQuotes';
  static const String requestDetail = 'requestDetail';
  static const String quoteDetail = 'quoteDetail';
  static const String notifications = 'notifications';
  static const String shop = 'shop';
  static const String shopEdit = 'shopEdit';
  static const String shopInbox = 'shopInbox';
  static const String shopQuotes = 'shopQuotes';
  static const String shopQuoteDetail = 'shopQuoteDetail';
  static const String shopQuoteRevise = 'shopQuoteRevise';
  static const String shopQuoteNew = 'shopQuoteNew';
  static const String shopRequestDetail = 'shopRequestDetail';
}

GoRouter createAppRouter({
  required AuthBloc authBloc,
  required CatalogRepository catalogRepository,
  required RequestRepository requestRepository,
  required ShopRepository shopRepository,
  required QuoteRepository quoteRepository,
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
          location == RoutePaths.notifications ||
          location.startsWith('/quotes/') ||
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
        path: RoutePaths.requestQuotes,
        name: RouteNames.requestQuotes,
        builder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          return BlocProvider<RequestQuotesCubit>(
            create: (_) => RequestQuotesCubit(repository: quoteRepository),
            child: RequestQuotesPage(requestId: requestId),
          );
        },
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
              quoteRepository: quoteRepository,
            ),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.quoteDetail,
        name: RouteNames.quoteDetail,
        builder: (context, state) {
          final quoteId = state.pathParameters['id'] ?? '';
          return BlocProvider<QuoteDetailCubit>(
            create: (_) => QuoteDetailCubit(repository: quoteRepository),
            child: QuoteDetailPage(quoteId: quoteId),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsPage(),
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
        path: RoutePaths.shopQuotes,
        name: RouteNames.shopQuotes,
        builder: (context, state) => BlocProvider<ShopQuotesCubit>(
          create: (_) => ShopQuotesCubit(repository: quoteRepository),
          child: const ShopQuotesPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.shopQuoteRevise,
        name: RouteNames.shopQuoteRevise,
        builder: (context, state) {
          final quoteId = state.pathParameters['id'] ?? '';
          return BlocProvider<ShopQuoteFormCubit>(
            create: (_) => ShopQuoteFormCubit(repository: quoteRepository),
            child: ShopQuoteFormPage.revise(
              quoteId: quoteId,
              shopRepository: shopRepository,
              quoteRepository: quoteRepository,
            ),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.shopQuoteDetail,
        name: RouteNames.shopQuoteDetail,
        builder: (context, state) {
          final quoteId = state.pathParameters['id'] ?? '';
          return BlocProvider<ShopQuoteDetailCubit>(
            create: (_) => ShopQuoteDetailCubit(repository: quoteRepository),
            child: ShopQuoteDetailPage(quoteId: quoteId),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.shopQuoteNew,
        name: RouteNames.shopQuoteNew,
        builder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          return BlocProvider<ShopQuoteFormCubit>(
            create: (_) => ShopQuoteFormCubit(repository: quoteRepository),
            child: ShopQuoteFormPage.create(
              requestId: requestId,
              shopRepository: shopRepository,
              quoteRepository: quoteRepository,
            ),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.shopRequestDetail,
        name: RouteNames.shopRequestDetail,
        builder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          return BlocProvider<ShopRequestDetailCubit>(
            create: (_) => ShopRequestDetailCubit(
              repository: shopRepository,
              quoteRepository: quoteRepository,
            ),
            child: ShopRequestDetailPage(
              requestId: requestId,
              repository: shopRepository,
              quoteRepository: quoteRepository,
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
