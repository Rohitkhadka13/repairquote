import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/quote_models.dart';
import '../bloc/shop_quotes_cubit.dart';
import '../bloc/shop_quotes_state.dart';
import '../quote_failure_messages.dart';
import '../quote_formatters.dart';
import '../widgets/quote_status_chip.dart';

/// Shop-owned estimate history across all statuses.
class ShopQuotesPage extends StatefulWidget {
  const ShopQuotesPage({super.key});

  @override
  State<ShopQuotesPage> createState() => _ShopQuotesPageState();
}

class _ShopQuotesPageState extends State<ShopQuotesPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<ShopQuotesCubit>().load());
  }

  Future<void> _openQuote(ShopQuote quote) async {
    await context.push(
      RoutePaths.shopQuoteDetail.replaceFirst(':id', quote.id),
    );
    if (mounted) {
      await context.read<ShopQuotesCubit>().refresh();
    }
  }

  void _backToShop() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.shop);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ShopQuotesCubit>().state;
    final cubit = context.read<ShopQuotesCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopQuotesTitle)),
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
    ShopQuotesState state,
    ShopQuotesCubit cubit,
  ) {
    if (state.isLoading && state.quotes.isEmpty) {
      return Center(
        key: const ValueKey('shop-quotes-loading'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.shopQuotesLoading),
          ],
        ),
      );
    }

    if (state.status == ShopQuotesStatus.failure && state.quotes.isEmpty) {
      return _ShopQuotesLoadError(
        message: state.failure == null
            ? l10n.quoteUnknownError
            : quoteFailureMessage(l10n, state.failure!),
        onRetry: () => unawaited(cubit.load()),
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
                  l10n.shopQuotesEmptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.shopQuotesEmptyBody, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: FilledButton(
                    key: const ValueKey('shop-quotes-empty-cta'),
                    onPressed: _backToShop,
                    child: Text(l10n.shopQuotesEmptyCta),
                  ),
                ),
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
                  _RefreshErrorBanner(
                    message: quoteFailureMessage(l10n, state.failure!),
                    onRetry: cubit.refresh,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                for (final quote in state.quotes) ...[
                  _ShopQuoteCard(
                    quote: quote,
                    onTap: () => unawaited(_openQuote(quote)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.isLimited)
                  Text(
                    l10n.shopQuotesLimited,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
    );
  }
}

class _ShopQuoteCard extends StatelessWidget {
  const _ShopQuoteCard({required this.quote, required this.onTap});

  final ShopQuote quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final request = quote.request;
    final device = request.deviceLabel.isEmpty
        ? l10n.shopQuotesRequestFallbackDevice
        : request.deviceLabel;
    final hasRevision = quote.supersedesQuote != null || quote.revisionNo > 1;

    return Card(
      key: ValueKey('shop-quote-card-${quote.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  QuoteStatusChip(status: quote.status),
                  if (hasRevision) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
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
                  const Spacer(),
                  if (quote.customerContact != null)
                    Icon(
                      Icons.contact_phone_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                device,
                style: textTheme.titleLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (request.problemLabel.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(request.problemLabel, style: textTheme.bodyMedium),
              ],
              if (request.areaLabel.isNotEmpty) ...[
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
                        request.areaLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                formatNpr(quote.totalCostNpr),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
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
                      l10n.shopQuotesCardExpires(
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

class _ShopQuotesLoadError extends StatelessWidget {
  const _ShopQuotesLoadError({required this.message, required this.onRetry});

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
              l10n.shopQuotesLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('shop-quotes-retry'),
              onPressed: onRetry,
              child: Text(l10n.quoteRetry),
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
      key: const ValueKey('shop-quotes-error-banner'),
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
