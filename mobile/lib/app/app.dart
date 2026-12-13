import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/catalog/domain/catalog_repository.dart';
import '../l10n/generated/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class RepairQuoteApp extends StatefulWidget {
  const RepairQuoteApp({
    super.key,
    required this.authBloc,
    required this.catalogRepository,
    this.router,
  });

  final AuthBloc authBloc;
  final CatalogRepository catalogRepository;

  /// Optional router injection for tests.
  final GoRouter? router;

  @override
  State<RepairQuoteApp> createState() => _RepairQuoteAppState();
}

class _RepairQuoteAppState extends State<RepairQuoteApp> {
  late final GoRouter _router =
      widget.router ??
      createAppRouter(
        authBloc: widget.authBloc,
        catalogRepository: widget.catalogRepository,
      );
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = widget.authBloc.stream.listen((_) {
      _router.refresh();
    });
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: widget.authBloc,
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
