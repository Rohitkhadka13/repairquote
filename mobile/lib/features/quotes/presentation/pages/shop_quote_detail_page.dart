import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/domain/request_models.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../../requests/presentation/widgets/request_status_chip.dart';
import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../bloc/shop_quote_detail_cubit.dart';
import '../bloc/shop_quote_detail_state.dart';
import '../quote_failure_messages.dart';
import '../quote_formatters.dart';
import '../widgets/quote_status_chip.dart';
import '../widgets/quote_widgets.dart';

/// Detail and management screen for one shop-owned estimate.
class ShopQuoteDetailPage extends StatefulWidget {
  const ShopQuoteDetailPage({super.key, required this.quoteId});

  final String quoteId;

  @override
  State<ShopQuoteDetailPage> createState() => _ShopQuoteDetailPageState();
}

class _ShopQuoteDetailPageState extends State<ShopQuoteDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<ShopQuoteDetailCubit>().load(widget.quoteId));
  }

  void _backToQuotes() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.shopQuotes);
    }
  }

  Future<void> _revise(ShopQuote quote) async {
    final saved = await context.push<ShopQuote>(
      RoutePaths.shopQuoteRevise.replaceFirst(':id', quote.id),
    );
    if (!mounted || saved == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.shopQuoteDetailRevisedSnackbar)),
    );
    context.pushReplacement(
      RoutePaths.shopQuoteDetail.replaceFirst(':id', saved.id),
    );
  }

  Future<void> _withdraw(ShopQuote quote) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.shopQuoteDetailWithdrawTitle),
        content: Text(l10n.shopQuoteDetailWithdrawBody),
        actions: [
          TextButton(
            key: const ValueKey('shop-quote-withdraw-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('shop-quote-withdraw-confirm'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.shopQuoteDetailWithdrawConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final ok = await context.read<ShopQuoteDetailCubit>().withdraw(quote.id);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.shopQuoteDetailWithdrawnSnackbar)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ShopQuoteDetailCubit>().state;
    final cubit = context.read<ShopQuoteDetailCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopQuoteDetailTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (state.status) {
              ShopQuoteDetailStatus.loading => Center(
                key: const ValueKey('shop-quote-detail-loading'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.shopQuoteDetailLoading),
                  ],
                ),
              ),
              ShopQuoteDetailStatus.failure => _buildFailure(
                context,
                l10n,
                state.failure,
                cubit,
              ),
              ShopQuoteDetailStatus.ready =>
                state.quote == null
                    ? _buildFailure(
                        context,
                        l10n,
                        const QuoteFailure.unknown(),
                        cubit,
                      )
                    : _buildReady(context, l10n, state),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFailure(
    BuildContext context,
    AppLocalizations l10n,
    QuoteFailure? failure,
    ShopQuoteDetailCubit cubit,
  ) {
    if (failure is QuoteForbiddenFailure) {
      return _ShopQuoteMessage(
        icon: Icons.lock_outline,
        title: l10n.shopQuoteDetailForbiddenTitle,
        body: l10n.shopQuoteDetailForbiddenBody,
        buttonKey: const ValueKey('shop-quote-detail-back'),
        buttonLabel: l10n.shopQuoteDetailBackToQuotes,
        onPressed: _backToQuotes,
      );
    }
    if (failure is QuoteNotFoundFailure) {
      return _ShopQuoteMessage(
        icon: Icons.receipt_long_outlined,
        title: l10n.shopQuoteDetailLoadFailedTitle,
        body: l10n.quoteNotFoundError,
        buttonKey: const ValueKey('shop-quote-detail-back'),
        buttonLabel: l10n.shopQuoteDetailBackToQuotes,
        onPressed: _backToQuotes,
      );
    }
    return _ShopQuoteMessage(
      icon: Icons.cloud_off_outlined,
      title: l10n.shopQuoteDetailLoadFailedTitle,
      body: failure == null
          ? l10n.quoteUnknownError
          : quoteFailureMessage(l10n, failure),
      buttonKey: const ValueKey('shop-quote-detail-retry'),
      buttonLabel: l10n.quoteRetry,
      onPressed: () => unawaited(cubit.load(widget.quoteId)),
    );
  }

  Widget _buildReady(
    BuildContext context,
    AppLocalizations l10n,
    ShopQuoteDetailState state,
  ) {
    final quote = state.quote!;
    final request = quote.request;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final supersedes = quote.supersedesQuote;
    final contact = quote.customerContact;
    final device = request.deviceLabel.isEmpty
        ? l10n.shopQuotesRequestFallbackDevice
        : request.deviceLabel;
    final requestExpires = request.expiresAt;
    final hasRevision = supersedes != null || quote.revisionNo > 1;
    final isPendingRevision =
        quote.status == QuoteStatus.submitted &&
        request.status == RepairRequestStatus.accepted &&
        supersedes != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        if (state.actionFailure != null) ...[
          _ErrorBanner(
            key: const ValueKey('shop-quote-detail-action-error'),
            message: quoteFailureMessage(l10n, state.actionFailure!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          children: [
            QuoteStatusChip(status: quote.status),
            if (hasRevision) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.shopQuoteRevisionBadge(number: quote.revisionNo),
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(device, style: textTheme.headlineSmall),
        if (isPendingRevision) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoNote(
            key: const ValueKey('shop-quote-detail-pending-note'),
            icon: Icons.hourglass_top_outlined,
            message: l10n.shopQuoteDetailPendingRevisionNote,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteDetailRequestTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          key: const ValueKey('shop-quote-detail-request-card'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestStatusLabel,
                  value: requestStatusLabel(l10n, request.status),
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestDeviceLabel,
                  value: device,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestProblemLabel,
                  value: request.problemLabel.isEmpty
                      ? l10n.requestsNoProblem
                      : request.problemLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestAreaLabel,
                  value: request.areaLabel.isEmpty
                      ? l10n.requestsNoArea
                      : request.areaLabel,
                ),
                if (requestExpires != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  QuoteDetailRow(
                    label: l10n.shopQuoteDetailRequestExpiresLabel,
                    value: formatRequestDateTime(requestExpires),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteDetailTermsTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        QuoteTermsCard(
          keyPrefix: 'shop-quote',
          labourCostNpr: quote.labourCostNpr,
          partsCostNpr: quote.partsCostNpr,
          totalCostNpr: quote.totalCostNpr,
          partQuality: quote.partQuality,
          estimatedDaysMin: quote.estimatedDaysMin,
          estimatedDaysMax: quote.estimatedDaysMax,
          expiresAt: quote.expiresAt,
          warrantyDays: quote.warrantyDays,
          warrantyText: quote.warrantyText,
          notes: quote.notes,
          conditions: quote.conditions,
          supersedesText: supersedes == null
              ? null
              : l10n.shopQuoteDetailRevisionOf(
                  number: supersedes.revisionNo,
                  amount: formatNpr(supersedes.totalCostNpr),
                ),
          revisionReason: quote.revisionReason,
        ),
        if (quote.canRevise || quote.canWithdraw) ...[
          const SizedBox(height: AppSpacing.lg),
          if (quote.canRevise) ...[
            FilledButton(
              key: const ValueKey('shop-quote-revise'),
              onPressed: state.isWithdrawing
                  ? null
                  : () => unawaited(_revise(quote)),
              child: Text(l10n.shopQuoteDetailRevise),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (quote.canWithdraw)
            OutlinedButton(
              key: const ValueKey('shop-quote-withdraw'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
              ),
              onPressed: state.isWithdrawing
                  ? null
                  : () => unawaited(_withdraw(quote)),
              child: state.isWithdrawing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.shopQuoteDetailWithdraw),
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.shopQuoteDetailCustomerContactTitle,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          key: const ValueKey('shop-quote-detail-contact-card'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: contact == null
                ? Text(
                    quote.isAccepted
                        ? l10n.shopQuoteDetailContactHiddenAccepted
                        : l10n.shopQuoteDetailContactHiddenPending,
                    key: const ValueKey('shop-quote-contact-hidden'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                : Column(
                    key: const ValueKey('shop-quote-customer-contact'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoNote(
                        icon: Icons.verified_user_outlined,
                        message: l10n.shopQuoteDetailCustomerContactNote,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      QuoteDetailRow(
                        label: l10n.shopQuoteDetailCustomerNameLabel,
                        value: contact.fullName,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      QuoteDetailRow(
                        label: l10n.shopQuoteDetailCustomerPhoneLabel,
                        value: contact.phone,
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteDetailHistoryTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: QuoteHistoryTimeline(
              entries: state.history,
              emptyLabel: l10n.shopQuoteDetailHistoryEmpty,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({super.key, required this.message});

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

class _ShopQuoteMessage extends StatelessWidget {
  const _ShopQuoteMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonKey,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final Key buttonKey;
  final String buttonLabel;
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
