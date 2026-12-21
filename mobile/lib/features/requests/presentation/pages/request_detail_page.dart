import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../quotes/domain/quote_repository.dart';
import '../../../quotes/presentation/widgets/request_quotes_entry.dart';
import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';
import '../../domain/request_repository.dart';
import '../bloc/request_detail_cubit.dart';
import '../bloc/request_detail_state.dart';
import '../bloc/requests_cubit.dart';
import '../request_failure_messages.dart';
import '../request_formatters.dart';
import '../widgets/authenticated_request_image.dart';
import '../widgets/request_status_chip.dart';

class RequestDetailPage extends StatefulWidget {
  const RequestDetailPage({
    super.key,
    required this.requestId,
    required this.repository,
    required this.quoteRepository,
  });

  final String requestId;
  final RequestRepository repository;
  final QuoteRepository quoteRepository;

  @override
  State<RequestDetailPage> createState() => _RequestDetailPageState();
}

class _RequestDetailPageState extends State<RequestDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<RequestDetailCubit>().load(widget.requestId));
  }

  Future<void> _edit(RepairRequest request) async {
    final detailCubit = context.read<RequestDetailCubit>();
    final requestsCubit = context.read<RequestsCubit>();
    await context.push('${RoutePaths.requestNew}?draftId=${request.id}');
    if (mounted) {
      await detailCubit.load(widget.requestId, silent: true);
      await requestsCubit.refresh();
    }
  }

  Future<void> _cancel(RepairRequest request) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.requestDetailCancelTitle),
        content: Text(l10n.requestDetailCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.requestDetailKeep),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.requestDetailCancelConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final cubit = context.read<RequestDetailCubit>();
    await cubit.cancel();
    if (!mounted) {
      return;
    }
    if (cubit.state.failure == null) {
      await context.read<RequestsCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<RequestDetailCubit>().state;
    final cubit = context.read<RequestDetailCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestDetailTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (state.status) {
              RequestDetailStatus.loading => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.requestDetailLoading),
                  ],
                ),
              ),
              RequestDetailStatus.failure => _DetailError(
                message: state.failure == null
                    ? l10n.requestUnknownError
                    : requestFailureMessage(l10n, state.failure!),
                onRetry: () => cubit.load(widget.requestId),
              ),
              RequestDetailStatus.ready => _DetailBody(
                request: state.request!,
                repository: widget.repository,
                quoteRepository: widget.quoteRepository,
                isCancelling: state.isCancelling,
                failure: state.failure,
                onEdit: () => unawaited(_edit(state.request!)),
                onCancel: () => unawaited(_cancel(state.request!)),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.request,
    required this.repository,
    required this.quoteRepository,
    required this.isCancelling,
    required this.failure,
    required this.onEdit,
    required this.onCancel,
  });

  final RepairRequest request;
  final RequestRepository repository;
  final QuoteRepository quoteRepository;
  final bool isCancelling;
  final RequestFailure? failure;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final status = request.status;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        if (failure != null) ...[
          _DetailBanner(message: requestFailureMessage(l10n, failure!)),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(request.deviceLabel, style: textTheme.headlineSmall),
            ),
            const SizedBox(width: AppSpacing.sm),
            RequestStatusChip(status: status),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.requestDetailPrivateNote,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _DetailCard(
          children: [
            _DetailRow(
              label: l10n.requestDetailProblemLabel,
              value: request.problemLabel.isEmpty
                  ? l10n.requestsNoProblem
                  : request.problemLabel,
            ),
            _DetailRow(
              label: l10n.requestDetailAreaLabel,
              value: request.areaLabel.isEmpty
                  ? l10n.requestsNoArea
                  : request.areaLabel,
            ),
            _DetailRow(
              label: l10n.requestDetailCreatedAtLabel,
              value: formatRequestDateTime(request.createdAt),
            ),
            _DetailRow(
              label: l10n.requestDetailUpdatedAtLabel,
              value: formatRequestDateTime(request.updatedAt),
            ),
            if (request.submittedAt != null)
              _DetailRow(
                label: l10n.requestDetailSubmittedAtLabel,
                value: formatRequestDateTime(request.submittedAt!),
              ),
            if (request.expiresAt != null)
              _DetailRow(
                label: l10n.requestDetailExpiresAtLabel,
                value: formatRequestDateTime(request.expiresAt!),
              ),
            if (request.cancelledAt != null)
              _DetailRow(
                label: l10n.requestDetailCancelledAtLabel,
                value: formatRequestDateTime(request.cancelledAt!),
              ),
            if (request.expiredAt != null)
              _DetailRow(
                label: l10n.requestDetailExpiredAtLabel,
                value: formatRequestDateTime(request.expiredAt!),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.requestDetailDescriptionTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(
          request.description?.trim().isNotEmpty == true
              ? request.description!
              : l10n.requestDetailDescriptionEmpty,
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(l10n.requestDetailPhotosTitle, style: textTheme.titleMedium),
            Text(
              l10n.requestsPhotoCount(count: request.imageCount),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (request.images.isEmpty)
          Text(
            l10n.requestDetailNoPhotos,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          _PhotoGrid(images: request.images, repository: repository),
        const SizedBox(height: AppSpacing.lg),
        _StatusNote(request: request),
        if (status == RepairRequestStatus.submitted ||
            status == RepairRequestStatus.accepted) ...[
          const SizedBox(height: AppSpacing.lg),
          RequestQuotesEntry(
            requestId: request.id,
            requestStatus: status,
            quoteRepository: quoteRepository,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (status == RepairRequestStatus.draft)
          FilledButton(
            key: const ValueKey('request-detail-edit'),
            onPressed: isCancelling ? null : onEdit,
            child: Text(l10n.requestDetailContinueEditing),
          ),
        if (status == RepairRequestStatus.draft ||
            status == RepairRequestStatus.submitted) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            key: const ValueKey('request-detail-cancel'),
            style: OutlinedButton.styleFrom(foregroundColor: colorScheme.error),
            onPressed: isCancelling ? null : onCancel,
            child: isCancelling
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.requestDetailCancelRequest),
          ),
        ],
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.sm),
              children[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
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

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.images, required this.repository});

  final List<RepairRequestImage> images;
  final RequestRepository repository;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        final image = images[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AuthenticatedRequestImage(
            key: ValueKey('request-detail-image-${image.id}'),
            repository: repository,
            image: image,
          ),
        );
      },
    );
  }
}

class _StatusNote extends StatelessWidget {
  const _StatusNote({required this.request});

  final RepairRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final note = switch (request.status) {
      RepairRequestStatus.draft => l10n.requestDetailDraftNote,
      RepairRequestStatus.submitted => l10n.requestDetailSubmittedNote,
      RepairRequestStatus.accepted => l10n.requestDetailAcceptedNote,
      RepairRequestStatus.cancelled => null,
      RepairRequestStatus.expired => null,
    };
    if (note == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              note,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBanner extends StatelessWidget {
  const _DetailBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(color: colorScheme.onErrorContainer),
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
              l10n.requestDetailLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('request-detail-retry'),
              onPressed: onRetry,
              child: Text(l10n.requestRetry),
            ),
          ],
        ),
      ),
    );
  }
}
