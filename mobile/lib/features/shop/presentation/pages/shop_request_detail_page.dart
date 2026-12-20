import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/authenticated_image.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../quotes/domain/quote_models.dart';
import '../../../quotes/domain/quote_repository.dart';
import '../../../quotes/presentation/quote_formatters.dart';
import '../../../quotes/presentation/widgets/quote_status_chip.dart';
import '../../../requests/domain/request_models.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';
import '../../domain/shop_repository.dart';
import '../bloc/shop_request_detail_cubit.dart';
import '../bloc/shop_request_detail_state.dart';
import '../shop_failure_messages.dart';

/// Privacy-safe request detail for an eligible active shop.
class ShopRequestDetailPage extends StatefulWidget {
  const ShopRequestDetailPage({
    super.key,
    required this.requestId,
    required this.repository,
    required this.quoteRepository,
  });

  final String requestId;
  final ShopRepository repository;
  final QuoteRepository quoteRepository;

  @override
  State<ShopRequestDetailPage> createState() => _ShopRequestDetailPageState();
}

class _ShopRequestDetailPageState extends State<ShopRequestDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<ShopRequestDetailCubit>().load(widget.requestId));
  }

  void _backToInbox() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.shopInbox);
    }
  }

  Future<void> _submitQuote() async {
    final saved = await context.push<ShopQuote>(
      RoutePaths.shopQuoteNew.replaceFirst(':id', widget.requestId),
    );
    if (!mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).shopRequestDetailQuoteSubmitted,
        ),
      ),
    );
    await context.read<ShopRequestDetailCubit>().load(widget.requestId);
  }

  Future<void> _openQuote(ShopQuote quote) async {
    await context.push(
      RoutePaths.shopQuoteDetail.replaceFirst(':id', quote.id),
    );
    if (mounted) {
      await context.read<ShopRequestDetailCubit>().load(widget.requestId);
    }
  }

  Future<void> _openQuotes() async {
    await context.push(RoutePaths.shopQuotes);
    if (mounted) {
      await context.read<ShopRequestDetailCubit>().load(widget.requestId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ShopRequestDetailCubit>().state;
    final cubit = context.read<ShopRequestDetailCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopRequestDetailTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (state.status) {
              ShopRequestDetailStatus.loading => Center(
                child: Column(
                  key: const ValueKey('shop-request-loading'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.shopRequestDetailLoading),
                  ],
                ),
              ),
              ShopRequestDetailStatus.failure => _buildFailure(
                context,
                l10n,
                state.failure,
                cubit,
              ),
              ShopRequestDetailStatus.ready =>
                state.request == null
                    ? _buildFailure(
                        context,
                        l10n,
                        const ShopFailure.unknown(),
                        cubit,
                      )
                    : _RequestDetailBody(
                        request: state.request!,
                        currentQuote: state.currentQuote,
                        repository: widget.repository,
                        onSubmitQuote: () => unawaited(_submitQuote()),
                        onOpenQuote: (quote) => unawaited(_openQuote(quote)),
                        onViewQuotes: () => unawaited(_openQuotes()),
                      ),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFailure(
    BuildContext context,
    AppLocalizations l10n,
    ShopFailure? failure,
    ShopRequestDetailCubit cubit,
  ) {
    if (failure is ShopNotFoundFailure || failure is ShopForbiddenFailure) {
      return _ShopRequestMessage(
        icon: Icons.event_busy_outlined,
        title: l10n.shopRequestDetailNotFoundTitle,
        body: l10n.shopRequestDetailNotFoundBody,
        buttonLabel: l10n.shopRequestDetailBackToInbox,
        buttonKey: const ValueKey('shop-request-back'),
        onPressed: _backToInbox,
      );
    }
    return _ShopRequestMessage(
      icon: Icons.cloud_off_outlined,
      title: l10n.shopRequestDetailLoadFailedTitle,
      body: failure == null
          ? l10n.shopUnknownError
          : shopFailureMessage(l10n, failure),
      buttonLabel: l10n.shopRetry,
      buttonKey: const ValueKey('shop-request-retry'),
      onPressed: () => unawaited(cubit.load(widget.requestId)),
    );
  }
}

class _RequestDetailBody extends StatelessWidget {
  const _RequestDetailBody({
    required this.request,
    required this.currentQuote,
    required this.repository,
    required this.onSubmitQuote,
    required this.onOpenQuote,
    required this.onViewQuotes,
  });

  final ShopRequest request;
  final ShopQuote? currentQuote;
  final ShopRepository repository;
  final VoidCallback onSubmitQuote;
  final ValueChanged<ShopQuote> onOpenQuote;
  final VoidCallback onViewQuotes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final device = request.deviceLabel.isEmpty
        ? l10n.shopRequestCardFallbackDevice
        : request.deviceLabel;
    final description = request.description?.trim() ?? '';
    final submittedAt = request.submittedAt;
    final expiresAt = request.expiresAt;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        Container(
          key: const ValueKey('shop-request-privacy-note'),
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
                  l10n.shopRequestDetailPrivacyNote,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(device, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _DetailRow(
                  label: l10n.shopRequestDetailDeviceLabel,
                  value: device,
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailRow(
                  label: l10n.shopRequestDetailProblemLabel,
                  value: request.problemLabel.isEmpty
                      ? l10n.requestsNoProblem
                      : request.problemLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailRow(
                  label: l10n.shopRequestDetailAreaLabel,
                  value: request.areaLabel.isEmpty
                      ? l10n.requestsNoArea
                      : request.areaLabel,
                ),
                if (submittedAt != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    label: l10n.shopRequestDetailSubmittedLabel,
                    value: formatRequestDateTime(submittedAt),
                  ),
                ],
                if (expiresAt != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(
                    label: l10n.shopRequestDetailExpiresLabel,
                    value: formatRequestDateTime(expiresAt),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.shopRequestDetailDescriptionTitle,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          description.isEmpty
              ? l10n.shopRequestDetailDescriptionEmpty
              : description,
          key: const ValueKey('shop-request-description'),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Text(
              l10n.shopRequestDetailPhotosTitle,
              style: textTheme.titleMedium,
            ),
            const Spacer(),
            Text(
              l10n.shopRequestDetailPhotoCount(count: request.imageCount),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (request.images.isEmpty)
          Text(
            l10n.shopRequestDetailNoPhotos,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          _ShopPhotoGrid(images: request.images, repository: repository),
        const SizedBox(height: AppSpacing.lg),
        _ShopQuoteActions(
          request: request,
          currentQuote: currentQuote,
          onSubmitQuote: onSubmitQuote,
          onOpenQuote: onOpenQuote,
          onViewQuotes: onViewQuotes,
        ),
      ],
    );
  }
}

class _ShopQuoteActions extends StatelessWidget {
  const _ShopQuoteActions({
    required this.request,
    required this.currentQuote,
    required this.onSubmitQuote,
    required this.onOpenQuote,
    required this.onViewQuotes,
  });

  final ShopRequest request;
  final ShopQuote? currentQuote;
  final VoidCallback onSubmitQuote;
  final ValueChanged<ShopQuote> onOpenQuote;
  final VoidCallback onViewQuotes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final quote = currentQuote;
    final isSubmitted = request.status == RepairRequestStatus.submitted;
    final isAccepted = request.status == RepairRequestStatus.accepted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isAccepted) ...[
          Container(
            key: const ValueKey('shop-request-accepted-note'),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.shopRequestDetailAcceptedNote,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (quote != null) ...[
          Card(
            key: const ValueKey('shop-request-current-quote'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.shopRequestDetailCurrentQuoteTitle,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      QuoteStatusChip(status: quote.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    formatNpr(quote.totalCostNpr),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    key: const ValueKey('shop-request-open-quote'),
                    onPressed: () => onOpenQuote(quote),
                    child: Text(l10n.shopRequestDetailViewEstimate),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ] else if (isSubmitted) ...[
          Container(
            key: const ValueKey('shop-request-no-quotes-note'),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.shopRequestDetailNoQuotesNote,
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const ValueKey('shop-request-submit-quote'),
            onPressed: onSubmitQuote,
            child: Text(l10n.shopRequestDetailSubmitQuote),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        OutlinedButton(
          key: const ValueKey('shop-request-view-quotes'),
          onPressed: onViewQuotes,
          child: Text(l10n.shopRequestDetailViewQuotes),
        ),
      ],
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

class _ShopPhotoGrid extends StatelessWidget {
  const _ShopPhotoGrid({required this.images, required this.repository});

  final List<RepairRequestImage> images;
  final ShopRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
          child: AuthenticatedPrivateImage(
            key: ValueKey('shop-request-image-${image.id}'),
            url: image.url,
            loadImage: repository.loadImage,
            semanticLabel: l10n.shopRequestDetailPhotosTitle,
          ),
        );
      },
    );
  }
}

class _ShopRequestMessage extends StatelessWidget {
  const _ShopRequestMessage({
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
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: colorScheme.onSurfaceVariant),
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
              onPressed: onPressed,
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
