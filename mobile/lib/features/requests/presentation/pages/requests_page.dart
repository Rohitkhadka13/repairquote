import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../notifications/presentation/widgets/notification_bell_button.dart';
import '../../domain/request_models.dart';
import '../bloc/requests_cubit.dart';
import '../bloc/requests_state.dart';
import '../request_failure_messages.dart';
import '../widgets/request_summary_card.dart';

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<RequestsCubit>();
    if (cubit.state.status == RequestsStatus.initial) {
      unawaited(cubit.load());
    }
  }

  Future<void> _open(RepairRequest request) async {
    final path = request.isDraft
        ? '${RoutePaths.requestNew}?draftId=${request.id}'
        : RoutePaths.requestDetail.replaceFirst(':id', request.id);
    await context.push(path);
    if (mounted) {
      await context.read<RequestsCubit>().refresh();
    }
  }

  Future<void> _startNew() async {
    await context.push(RoutePaths.requestNew);
    if (mounted) {
      await context.read<RequestsCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<RequestsCubit>().state;
    final cubit = context.read<RequestsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.requestsTitle),
        actions: [
          const NotificationBellButton(),
          IconButton(
            key: const ValueKey('requests-new'),
            tooltip: l10n.requestsNew,
            onPressed: () => unawaited(_startNew()),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: RefreshIndicator(
              onRefresh: cubit.refresh,
              child: _body(context, l10n, state, cubit),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    RequestsState state,
    RequestsCubit cubit,
  ) {
    if (state.isLoading && state.requests.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: AppSpacing.xxxl),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.requestsLoading,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      );
    }

    if (state.status == RequestsStatus.failure && state.requests.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.requestsLoadFailedTitle,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            state.failure == null
                ? l10n.requestUnknownError
                : requestFailureMessage(l10n, state.failure!),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: FilledButton(
              key: const ValueKey('requests-retry'),
              onPressed: cubit.load,
              child: Text(l10n.requestRetry),
            ),
          ),
        ],
      );
    }

    if (state.requests.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Icon(
            Icons.assignment_outlined,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.requestsEmptyTitle,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.requestsEmptyBody, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: FilledButton(
              key: const ValueKey('requests-empty-cta'),
              onPressed: () => unawaited(_startNew()),
              child: Text(l10n.requestsEmptyCta),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        if (state.failure != null) ...[
          _RefreshError(
            message: requestFailureMessage(l10n, state.failure!),
            onRetry: cubit.refresh,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(
          l10n.requestsPrivateNote,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final request in state.requests) ...[
          RequestSummaryCard(
            key: ValueKey('request-card-${request.id}'),
            request: request,
            onTap: () => unawaited(_open(request)),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.requests.length >= 50)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              l10n.requestsLimited,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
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
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context).requestRetry),
          ),
        ],
      ),
    );
  }
}
