import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';
import '../bloc/shop_cubit.dart';
import '../bloc/shop_inbox_cubit.dart';
import '../bloc/shop_inbox_state.dart';
import '../bloc/shop_state.dart';
import '../shop_failure_messages.dart';
import '../widgets/shop_request_card.dart';

/// Eligible-request inbox for an approved, active shop.
class ShopInboxPage extends StatefulWidget {
  const ShopInboxPage({super.key});

  @override
  State<ShopInboxPage> createState() => _ShopInboxPageState();
}

class _ShopInboxPageState extends State<ShopInboxPage> {
  bool _inboxRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInbox());
  }

  void _ensureInbox() {
    if (!mounted) {
      return;
    }
    final shop = context.read<ShopCubit>();
    if (shop.state.status == ShopLoadStatus.initial) {
      unawaited(shop.load());
      return;
    }
    final business = shop.state.business;
    if (business == null || business.status != BusinessStatus.active) {
      return;
    }
    if (_inboxRequested) {
      return;
    }
    _inboxRequested = true;
    final inbox = context.read<ShopInboxCubit>();
    if (inbox.state.status == ShopInboxStatus.initial) {
      unawaited(inbox.load());
    }
  }

  Future<void> _openRequest(ShopRequest request) async {
    await context.push(
      RoutePaths.shopRequestDetail.replaceFirst(':id', request.id),
    );
    if (mounted) {
      await context.read<ShopInboxCubit>().refresh();
    }
  }

  void _backToShop() {
    context.go(RoutePaths.shop);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shopState = context.watch<ShopCubit>().state;
    final inboxState = context.watch<ShopInboxCubit>().state;
    final inboxCubit = context.read<ShopInboxCubit>();
    final business = shopState.business;
    final isActive = business?.status == BusinessStatus.active;

    return BlocListener<ShopCubit, ShopState>(
      listener: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _ensureInbox());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.shopInboxTitle),
          actions: [
            if (isActive)
              IconButton(
                key: const ValueKey('shop-inbox-refresh'),
                tooltip: l10n.shopInboxRefresh,
                onPressed: inboxState.isLoading
                    ? null
                    : () => unawaited(inboxCubit.refresh()),
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: _body(
                context,
                l10n,
                shopState,
                inboxState,
                inboxCubit,
                isActive,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    ShopState shopState,
    ShopInboxState inboxState,
    ShopInboxCubit inboxCubit,
    bool isActive,
  ) {
    final business = shopState.business;
    if (business == null) {
      if (shopState.status == ShopLoadStatus.failure) {
        return _InboxMessage(
          icon: Icons.cloud_off_outlined,
          title: l10n.shopLoadFailedTitle,
          body: shopState.failure == null
              ? l10n.shopUnknownError
              : shopFailureMessage(l10n, shopState.failure!),
          buttonLabel: l10n.shopRetry,
          buttonKey: const ValueKey('shop-inbox-shop-retry'),
          onPressed: context.read<ShopCubit>().load,
        );
      }
      if (shopState.status == ShopLoadStatus.ready) {
        return _LockedInbox(onBack: _backToShop);
      }
      return Center(
        child: Column(
          key: const ValueKey('shop-inbox-shop-loading'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.shopLoading),
          ],
        ),
      );
    }

    if (!isActive || inboxState.failure is ShopForbiddenFailure) {
      return _LockedInbox(onBack: _backToShop);
    }

    if (inboxState.isLoading && inboxState.requests.isEmpty) {
      return Center(
        child: Column(
          key: const ValueKey('shop-inbox-loading'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.shopInboxLoading),
          ],
        ),
      );
    }

    if (inboxState.status == ShopInboxStatus.failure &&
        inboxState.requests.isEmpty) {
      return _InboxMessage(
        icon: Icons.cloud_off_outlined,
        title: l10n.shopInboxLoadFailedTitle,
        body: inboxState.failure == null
            ? l10n.shopUnknownError
            : shopFailureMessage(l10n, inboxState.failure!),
        buttonLabel: l10n.shopRetry,
        buttonKey: const ValueKey('shop-inbox-retry'),
        onPressed: inboxCubit.load,
      );
    }

    if (inboxState.requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: inboxCubit.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            const _PrivacyNote(),
            const SizedBox(height: AppSpacing.xxl),
            Column(
              key: const ValueKey('shop-inbox-empty'),
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.shopInboxEmptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.shopInboxEmptyBody, textAlign: TextAlign.center),
              ],
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: inboxCubit.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          const _PrivacyNote(),
          if (inboxState.failure != null) ...[
            const SizedBox(height: AppSpacing.md),
            _RefreshErrorBanner(
              message: shopFailureMessage(l10n, inboxState.failure!),
              onRetry: inboxCubit.refresh,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          for (final request in inboxState.requests) ...[
            ShopRequestCard(
              key: ValueKey('shop-request-card-${request.id}'),
              request: request,
              onTap: () => unawaited(_openRequest(request)),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (inboxState.isLimited)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                l10n.shopInboxLimited,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('shop-inbox-privacy-note'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline,
            size: 20,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.shopInboxPrivateNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedInbox extends StatelessWidget {
  const _LockedInbox({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        key: const ValueKey('shop-inbox-locked'),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 44, color: colorScheme.primary),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.shopInboxUnavailableTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.shopInboxUnavailableBody, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('shop-inbox-back'),
              onPressed: onBack,
              child: Text(l10n.shopInboxBackToShop),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxMessage extends StatelessWidget {
  const _InboxMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.buttonKey,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final String buttonLabel;
  final Key buttonKey;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: colorScheme.error),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(body, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: buttonKey,
              onPressed: () => unawaited(onPressed()),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('shop-inbox-error-banner'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
          TextButton(
            key: const ValueKey('shop-inbox-refresh-retry'),
            onPressed: () => unawaited(onRetry()),
            child: Text(l10n.shopRetry),
          ),
        ],
      ),
    );
  }
}
