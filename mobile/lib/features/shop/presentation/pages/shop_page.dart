import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/catalog_repository.dart';
import '../../../notifications/presentation/widgets/notification_bell_button.dart';
import '../../domain/shop_models.dart';
import '../bloc/shop_cubit.dart';
import '../bloc/shop_form_cubit.dart';
import '../bloc/shop_state.dart';
import '../shop_failure_messages.dart';
import '../widgets/business_form_view.dart';

/// Owner shop home: onboarding when no profile exists, otherwise status and
/// profile controls. Inbox access is offered only while the shop is active.
class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.catalogRepository});

  final CatalogRepository catalogRepository;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final cubit = context.read<ShopCubit>();
      if (cubit.state.status == ShopLoadStatus.initial) {
        unawaited(cubit.load());
      } else if (cubit.state.business == null && cubit.state.failure != null) {
        cubit.clearFailure();
      }
    });
  }

  Future<void> _openEdit() async {
    final saved = await context.push<bool>(RoutePaths.shopEdit);
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).shopFormSaved)),
      );
    }
  }

  Future<void> _openInbox() async {
    await context.push(RoutePaths.shopInbox);
  }

  Future<void> _openQuotes() async {
    await context.push(RoutePaths.shopQuotes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ShopCubit>().state;
    final cubit = context.read<ShopCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shopTitle),
        actions: const [NotificationBellButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _body(context, l10n, state, cubit),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    ShopState state,
    ShopCubit cubit,
  ) {
    final business = state.business;
    if (business == null) {
      if (state.status == ShopLoadStatus.failure) {
        return _ShopLoadError(
          message: state.failure == null
              ? l10n.shopUnknownError
              : shopFailureMessage(l10n, state.failure!),
          onRetry: cubit.load,
        );
      }
      if (state.status == ShopLoadStatus.ready) {
        return _ShopOnboardingView(
          catalogRepository: widget.catalogRepository,
          isSaving: state.isSaving,
        );
      }
      return Center(
        child: Column(
          key: const ValueKey('shop-loading'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.shopLoading),
          ],
        ),
      );
    }

    return _ShopDashboard(
      state: state,
      business: business,
      onRefresh: () => cubit.load(refresh: true),
      onEdit: () => unawaited(_openEdit()),
      onInbox: () => unawaited(_openInbox()),
      onQuotes: () => unawaited(_openQuotes()),
    );
  }
}

class _ShopOnboardingView extends StatefulWidget {
  const _ShopOnboardingView({
    required this.catalogRepository,
    required this.isSaving,
  });

  final CatalogRepository catalogRepository;
  final bool isSaving;

  @override
  State<_ShopOnboardingView> createState() => _ShopOnboardingViewState();
}

class _ShopOnboardingViewState extends State<_ShopOnboardingView> {
  late final ShopFormCubit _formCubit = ShopFormCubit(
    repository: widget.catalogRepository,
  )..load();

  @override
  void dispose() {
    unawaited(_formCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final shopState = context.watch<ShopCubit>().state;

    return BlocProvider<ShopFormCubit>.value(
      value: _formCubit,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.shopOnboardingTitle, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.shopOnboardingBody),
            const SizedBox(height: AppSpacing.xl),
            BusinessFormView(
              submitLabel: l10n.shopFormSubmit,
              savingLabel: l10n.shopFormSaving,
              isSaving: shopState.isSaving,
              saveFailure: shopState.failure,
              onSubmit:
                  ({
                    required input,
                    required serviceAreaIds,
                    required repairCategoryIds,
                  }) => context.read<ShopCubit>().createBusiness(
                    input: input,
                    serviceAreaIds: serviceAreaIds,
                    repairCategoryIds: repairCategoryIds,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopDashboard extends StatelessWidget {
  const _ShopDashboard({
    required this.state,
    required this.business,
    required this.onRefresh,
    required this.onEdit,
    required this.onInbox,
    required this.onQuotes,
  });

  final ShopState state;
  final BusinessProfile business;
  final Future<void> Function() onRefresh;
  final VoidCallback onEdit;
  final VoidCallback onInbox;
  final VoidCallback onQuotes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = business.status;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          _StatusPanel(status: status),
          if (status == BusinessStatus.pending) ...[
            const SizedBox(height: AppSpacing.md),
            _InfoNote(
              key: const ValueKey('shop-pending-review'),
              icon: Icons.fact_check_outlined,
              title: l10n.shopPendingReviewTitle,
              body: l10n.shopPendingReviewBody,
            ),
          ],
          if (state.failure != null) ...[
            const SizedBox(height: AppSpacing.md),
            _RefreshErrorBanner(
              message: shopFailureMessage(l10n, state.failure!),
              onRetry: onRefresh,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _ProfileCard(business: business),
          const SizedBox(height: AppSpacing.lg),
          if (status == BusinessStatus.active) ...[
            FilledButton(
              key: const ValueKey('shop-open-inbox'),
              onPressed: onInbox,
              child: Text(l10n.shopOpenInbox),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              key: const ValueKey('shop-open-quotes'),
              onPressed: onQuotes,
              child: Text(l10n.shopOpenQuotes),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              key: const ValueKey('shop-edit-profile'),
              onPressed: onEdit,
              child: Text(l10n.shopEditProfile),
            ),
          ] else if (status == BusinessStatus.pending ||
              status == BusinessStatus.suspended) ...[
            OutlinedButton(
              key: const ValueKey('shop-edit-profile'),
              onPressed: onEdit,
              child: Text(l10n.shopEditProfile),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.status});

  final BusinessStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (key, icon, background, foreground, title, body) = switch (status) {
      BusinessStatus.pending => (
        'shop-status-pending',
        Icons.hourglass_empty,
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        l10n.shopPendingTitle,
        l10n.shopPendingBody,
      ),
      BusinessStatus.active => (
        'shop-status-active',
        Icons.check_circle_outline,
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        l10n.shopActiveTitle,
        l10n.shopActiveBody,
      ),
      BusinessStatus.suspended => (
        'shop-status-suspended',
        Icons.pause_circle_outline,
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        l10n.shopSuspendedTitle,
        l10n.shopSuspendedBody,
      ),
      BusinessStatus.closed => (
        'shop-status-closed',
        Icons.block,
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        l10n.shopClosedTitle,
        l10n.shopClosedBody,
      ),
    };

    return Container(
      key: ValueKey(key),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: textTheme.bodyMedium?.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(body, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.business});

  final BusinessProfile business;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final description = business.description?.trim() ?? '';
    final serviceAreas = business.serviceAreas
        .map((area) => area.label)
        .join(', ');
    final categories = business.repairCategories
        .map((category) => category.name)
        .join(', ');

    return Card(
      key: const ValueKey('shop-profile-card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              business.name,
              key: const ValueKey('shop-profile-name'),
              style: textTheme.titleLarge,
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(description, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.md),
            _ProfileRow(
              label: l10n.shopDashboardPhoneLabel,
              value: business.phone,
            ),
            const SizedBox(height: AppSpacing.sm),
            _ProfileRow(
              label: l10n.shopDashboardLocationLabel,
              value: business.primaryAreaLabel,
            ),
            const SizedBox(height: AppSpacing.sm),
            _ProfileRow(
              label: l10n.shopDashboardAreasLabel,
              value: serviceAreas,
            ),
            const SizedBox(height: AppSpacing.sm),
            _ProfileRow(
              label: l10n.shopDashboardCategoriesLabel,
              value: categories,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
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

class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      key: const ValueKey('shop-error-banner'),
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
            key: const ValueKey('shop-refresh-retry'),
            onPressed: () => unawaited(onRetry()),
            child: Text(l10n.shopRetry),
          ),
        ],
      ),
    );
  }
}

class _ShopLoadError extends StatelessWidget {
  const _ShopLoadError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.shopLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('shop-retry'),
              onPressed: () => unawaited(onRetry()),
              child: Text(l10n.shopRetry),
            ),
          ],
        ),
      ),
    );
  }
}
