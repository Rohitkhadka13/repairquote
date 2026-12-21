import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/auth_failure_messages.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/widgets/auth_message_banner.dart';
import '../../../notifications/presentation/widgets/notification_bell_button.dart';
import '../../../requests/domain/request_models.dart';
import '../../../requests/presentation/bloc/requests_cubit.dart';
import '../../../requests/presentation/bloc/requests_state.dart';
import '../../../requests/presentation/request_failure_messages.dart';
import '../../../requests/presentation/widgets/request_summary_card.dart';

/// Authenticated home with the request snapshot and account actions.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    final requests = context.read<RequestsCubit>();
    if (requests.state.status == RequestsStatus.initial) {
      unawaited(requests.load());
    }
  }

  Future<void> _pushAndRefresh(String location) async {
    await context.push(location);
    if (mounted) {
      await context.read<RequestsCubit>().refresh();
    }
  }

  Future<void> _startNew() => _pushAndRefresh(RoutePaths.requestNew);

  Future<void> _continueDraft(RepairRequest draft) =>
      _pushAndRefresh('${RoutePaths.requestNew}?draftId=${draft.id}');

  Future<void> _openRequest(RepairRequest request) =>
      _pushAndRefresh(RoutePaths.requestDetail.replaceFirst(':id', request.id));

  Future<void> _openRequests() => _pushAndRefresh(RoutePaths.requests);

  Future<void> _openShop() async {
    await context.push(RoutePaths.shop);
  }

  Future<void> _confirmLogoutAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.homeSignOutAllConfirmTitle),
        content: Text(l10n.homeSignOutAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.homeSignOutAll),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutAllRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthBloc>().state;
    final requests = context.watch<RequestsCubit>();
    final user = authState.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: const [NotificationBellButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: RefreshIndicator(
              onRefresh: requests.refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (authState.failure != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: AuthMessageBanner(
                          message: authFailureMessage(l10n, authState.failure!),
                        ),
                      ),
                    Text(
                      l10n.homeGreeting(name: user.fullName),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _StartRequestCard(onTap: _startNew),
                    const SizedBox(height: AppSpacing.lg),
                    _RequestsSnapshot(
                      state: requests.state,
                      onContinueDraft: _continueDraft,
                      onOpenRequest: _openRequest,
                      onSeeAll: _openRequests,
                      onRetry: requests.load,
                      onStart: _startNew,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ShopEntryCard(onOpenShop: () => unawaited(_openShop())),
                    const SizedBox(height: AppSpacing.lg),
                    _AccountCard(user: user),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: authState.isSubmitting
                          ? null
                          : () => context.read<AuthBloc>().add(
                              const AuthLogoutRequested(),
                            ),
                      child: authState.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.homeSignOut),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: authState.isSubmitting
                          ? null
                          : () => _confirmLogoutAll(context),
                      child: Text(l10n.homeSignOutAll),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestsSnapshot extends StatelessWidget {
  const _RequestsSnapshot({
    required this.state,
    required this.onContinueDraft,
    required this.onOpenRequest,
    required this.onSeeAll,
    required this.onRetry,
    required this.onStart,
  });

  final RequestsState state;
  final ValueChanged<RepairRequest> onContinueDraft;
  final ValueChanged<RepairRequest> onOpenRequest;
  final VoidCallback onSeeAll;
  final VoidCallback onRetry;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final draft = state.latestDraft;
    final submitted = state.latestSubmitted;

    if (state.isLoading && state.requests.isEmpty) {
      return Row(
        key: const ValueKey('home-requests-loading'),
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(l10n.homeRequestsLoading, style: textTheme.bodyMedium),
          ),
        ],
      );
    }

    if (state.status == RequestsStatus.failure && state.requests.isEmpty) {
      return _HomeBanner(
        message: state.failure == null
            ? l10n.requestUnknownError
            : requestFailureMessage(l10n, state.failure!),
        onRetry: onRetry,
      );
    }

    if (draft != null) {
      return _DraftCard(draft: draft, onContinue: () => onContinueDraft(draft));
    }

    if (submitted != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(l10n.homeRequestsTitle, style: textTheme.titleMedium),
              TextButton(
                key: const ValueKey('home-see-all-requests'),
                onPressed: onSeeAll,
                child: Text(l10n.homeSeeAllRequests),
              ),
            ],
          ),
          RequestSummaryCard(
            key: const ValueKey('home-request-summary'),
            request: submitted,
            onTap: () => onOpenRequest(submitted),
          ),
        ],
      );
    }

    if (state.requests.isNotEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: const ValueKey('home-see-all-requests'),
          onPressed: onSeeAll,
          child: Text(l10n.homeSeeAllRequests),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.draft, required this.onContinue});

  final RepairRequest draft;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('home-draft-card'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.edit_note_outlined,
                color: colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.homeDraftTitle,
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            draft.deviceLabel.isEmpty ? l10n.homeDraftBody : draft.deviceLabel,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              key: const ValueKey('home-continue-draft'),
              onPressed: onContinue,
              child: Text(l10n.homeContinueDraft),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBanner extends StatelessWidget {
  const _HomeBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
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
            key: const ValueKey('home-requests-retry'),
            onPressed: onRetry,
            child: Text(l10n.requestRetry),
          ),
        ],
      ),
    );
  }
}

class _StartRequestCard extends StatelessWidget {
  const _StartRequestCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const ValueKey('home-start-request'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.handyman_outlined, color: colorScheme.onPrimaryContainer),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.homeStartRequestTitle,
            style: textTheme.titleLarge?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.homeStartRequestBody,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const ValueKey('home-start-request-cta'),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            onPressed: onTap,
            child: Text(l10n.homeStartRequestCta),
          ),
        ],
      ),
    );
  }
}

class _ShopEntryCard extends StatelessWidget {
  const _ShopEntryCard({required this.onOpenShop});

  final VoidCallback onOpenShop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: const ValueKey('home-shop-card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.storefront_outlined, color: colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.homeShopTitle, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.homeShopBody,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(
              key: const ValueKey('home-shop-tools'),
              onPressed: onOpenShop,
              child: Text(l10n.homeShopCta),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeAccountTitle, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            _AccountRow(label: l10n.homeNameLabel, value: user.fullName),
            const SizedBox(height: AppSpacing.sm),
            _AccountRow(label: l10n.homeEmailLabel, value: user.email),
            const SizedBox(height: AppSpacing.sm),
            _AccountRow(
              label: l10n.homePhoneLabel,
              value: user.phone ?? l10n.homePhoneNotSet,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Text(value, style: textTheme.bodyMedium)),
      ],
    );
  }
}
