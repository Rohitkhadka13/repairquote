import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/quote_models.dart';
import '../bloc/request_quotes_cubit.dart';
import '../bloc/request_quotes_state.dart';
import '../quote_failure_messages.dart';
import '../quote_formatters.dart';
import '../widgets/quote_status_chip.dart';

/// Customer comparison list of current estimates for one repair request.
class RequestQuotesPage extends StatefulWidget {
  const RequestQuotesPage({super.key, required this.requestId});

  final String requestId;

  @override
  State<RequestQuotesPage> createState() => _RequestQuotesPageState();
}

class _RequestQuotesPageState extends State<RequestQuotesPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<RequestQuotesCubit>().load(widget.requestId));
  }

  Future<void> _openQuote(CustomerQuote quote) async {
    await context.push(RoutePaths.quoteDetail.replaceFirst(':id', quote.id));
    if (mounted) {
      await context.read<RequestQuotesCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<RequestQuotesCubit>().state;
    final cubit = context.read<RequestQuotesCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestQuotesTitle)),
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
    RequestQuotesState state,
    RequestQuotesCubit cubit,
  ) {
    if (state.isLoading && state.quotes.isEmpty) {
      return Center(
        key: const ValueKey('request-quotes-loading'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.requestQuotesLoading),
          ],
        ),
      );
    }

    if (state.status == RequestQuotesStatus.failure && state.quotes.isEmpty) {
      return _QuotesLoadError(
        message: state.failure == null
            ? l10n.quoteUnknownError
            : quoteFailureMessage(l10n, state.failure!),
        onRetry: () => unawaited(cubit.load(widget.requestId)),
      );
    }

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: state.quotes.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Icon(
                  Icons.request_quote_outlined,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.requestQuotesEmptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.requestQuotesEmptyBody, textAlign: TextAlign.center),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                if (state.failure != null) ...[
                  _ErrorBanner(
                    message: quoteFailureMessage(l10n, state.failure!),
                    onRetry: cubit.refresh,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  l10n.requestQuotesPrivateNote,
                  key: const ValueKey('request-quotes-private-note'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.requestQuotesSortLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final sort in QuoteSort.values)
                      ChoiceChip(
                        key: ValueKey('request-quotes-sort-${sort.name}'),
                        label: Text(_sortLabel(l10n, sort)),
                        selected: state.sort == sort,
                        onSelected: (_) => cubit.setSort(sort),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final quote in state.sortedQuotes) ...[
                  _CustomerQuoteCard(
                    quote: quote,
                    onTap: () => unawaited(_openQuote(quote)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.quotes.length >= RequestQuotesCubit.pageSize)
                  Text(
                    l10n.requestQuotesLimited,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
    );
  }

  String _sortLabel(AppLocalizations l10n, QuoteSort sort) {
    return switch (sort) {
      QuoteSort.newest => l10n.requestQuotesSortNewest,
      QuoteSort.lowestTotal => l10n.requestQuotesSortLowest,
      QuoteSort.fastest => l10n.requestQuotesSortFastest,
      QuoteSort.soonestExpiry => l10n.requestQuotesSortExpiry,
    };
  }
}

class _CustomerQuoteCard extends StatelessWidget {
  const _CustomerQuoteCard({required this.quote, required this.onTap});

  final CustomerQuote quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final area = quote.business.primaryArea;
    final supersedes = quote.supersedesQuote;

    return Card(
      key: ValueKey('customer-quote-card-${quote.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      quote.business.name,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  QuoteStatusChip(status: quote.status),
                ],
              ),
              if (area != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        area.label,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (quote.isPendingRevision) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  key: ValueKey('customer-quote-pending-${quote.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.requestQuotesPendingRevisionBadge(
                      number: quote.revisionNo,
                    ),
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (supersedes != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.requestQuotesRevisionOf(
                    number: supersedes.revisionNo,
                    amount: formatNpr(supersedes.totalCostNpr),
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                formatNpr(quote.totalCostNpr),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    '${l10n.requestQuotesLabour}: '
                    '${formatNpr(quote.labourCostNpr)}',
                    style: textTheme.bodySmall,
                  ),
                  Text(
                    '${l10n.requestQuotesParts}: '
                    '${formatNpr(quote.partsCostNpr)}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  _IconText(
                    icon: Icons.timer_outlined,
                    text: quoteEstimatedDaysLabel(
                      l10n,
                      min: quote.estimatedDaysMin,
                      max: quote.estimatedDaysMax,
                    ),
                  ),
                  _IconText(
                    icon: Icons.verified_outlined,
                    text: partQualityLabel(l10n, quote.partQuality),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.requestQuotesExpires(
                        date: formatRequestDate(quote.expiresAt),
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _QuotesLoadError extends StatelessWidget {
  const _QuotesLoadError({required this.message, required this.onRetry});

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
              l10n.requestQuotesLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('request-quotes-retry'),
              onPressed: onRetry,
              child: Text(l10n.quoteRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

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
            onPressed: () => unawaited(onRetry()),
            child: Text(l10n.quoteRetry),
          ),
        ],
      ),
    );
  }
}
