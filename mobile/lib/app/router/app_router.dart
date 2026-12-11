import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';
import '../../features/launch/presentation/pages/launch_page.dart';
import '../../l10n/generated/app_localizations.dart';

/// Central route names. Paths and names are added only when a screen exists.
abstract final class RouteNames {
  static const String launch = 'launch';
  static const String launchPath = '/';
}

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: RouteNames.launchPath,
    routes: [
      GoRoute(
        path: RouteNames.launchPath,
        name: RouteNames.launch,
        builder: (context, state) => const LaunchPage(),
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
