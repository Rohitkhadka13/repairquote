import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/catalog/domain/catalog_repository.dart';
import '../features/notifications/domain/notification_repository.dart';
import '../features/notifications/presentation/bloc/notifications_cubit.dart';
import '../features/quotes/domain/quote_repository.dart';
import '../features/requests/domain/request_repository.dart';
import '../features/requests/presentation/bloc/requests_cubit.dart';
import '../features/shop/domain/shop_repository.dart';
import '../features/shop/presentation/bloc/shop_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class RepairQuoteApp extends StatefulWidget {
  const RepairQuoteApp({
    super.key,
    required this.authBloc,
    required this.catalogRepository,
    required this.requestRepository,
    required this.shopRepository,
    required this.quoteRepository,
    required this.notificationRepository,
    required this.photoPicker,
    this.router,
  });

  final AuthBloc authBloc;
  final CatalogRepository catalogRepository;
  final RequestRepository requestRepository;
  final ShopRepository shopRepository;
  final QuoteRepository quoteRepository;
  final NotificationRepository notificationRepository;
  final PhotoPicker photoPicker;

  /// Optional router injection for tests.
  final GoRouter? router;

  @override
  State<RepairQuoteApp> createState() => _RepairQuoteAppState();
}

class _RepairQuoteAppState extends State<RepairQuoteApp> {
  late final RequestsCubit _requestsCubit = RequestsCubit(
    repository: widget.requestRepository,
  );
  late final ShopCubit _shopCubit = ShopCubit(
    repository: widget.shopRepository,
  );
  late final NotificationsCubit _notificationsCubit = NotificationsCubit(
    repository: widget.notificationRepository,
  );
  late final GoRouter _router =
      widget.router ??
      createAppRouter(
        authBloc: widget.authBloc,
        catalogRepository: widget.catalogRepository,
        requestRepository: widget.requestRepository,
        shopRepository: widget.shopRepository,
        quoteRepository: widget.quoteRepository,
        photoPicker: widget.photoPicker,
      );
  StreamSubscription<AuthState>? _authSubscription;
  late AuthStatus _lastAuthStatus;

  @override
  void initState() {
    super.initState();
    _lastAuthStatus = widget.authBloc.state.status;
    _authSubscription = widget.authBloc.stream.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(AuthState state) {
    _router.refresh();
    if (state.status == AuthStatus.authenticated &&
        _lastAuthStatus != AuthStatus.authenticated) {
      unawaited(_requestsCubit.load());
      unawaited(_notificationsCubit.load());
    } else if (state.status != AuthStatus.authenticated &&
        _lastAuthStatus == AuthStatus.authenticated) {
      _requestsCubit.clear();
      _shopCubit.clear();
      _notificationsCubit.clear();
    }
    _lastAuthStatus = state.status;
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    unawaited(_requestsCubit.close());
    unawaited(_shopCubit.close());
    unawaited(_notificationsCubit.close());
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: widget.authBloc),
        BlocProvider<RequestsCubit>.value(value: _requestsCubit),
        BlocProvider<ShopCubit>.value(value: _shopCubit),
        BlocProvider<NotificationsCubit>.value(value: _notificationsCubit),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
