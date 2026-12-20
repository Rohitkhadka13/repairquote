import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../requests/domain/request_models.dart';
import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';

/// Entry point shown on a customer request detail for estimates.
///
/// Loads the owner's current estimates lazily so the request screen stays
/// usable if the quote summary cannot be fetched.
class RequestQuotesEntry extends StatefulWidget {
  const RequestQuotesEntry({
    super.key,
    required this.requestId,
    required this.requestStatus,
    required this.quoteRepository,
  });

  final String requestId;
  final RepairRequestStatus requestStatus;
  final QuoteRepository quoteRepository;

  @override
  State<RequestQuotesEntry> createState() => _RequestQuotesEntryState();
}

class _RequestQuotesEntryState extends State<RequestQuotesEntry> {
  bool _loading = true;
  List<CustomerQuote> _quotes = const [];
  QuoteFailure? _failure;

  bool get _eligible =>
      widget.requestStatus == RepairRequestStatus.submitted ||
      widget.requestStatus == RepairRequestStatus.accepted;

  @override
  void initState() {
    super.initState();
    if (_eligible) {
      unawaited(_load(showLoading: false));
    } else {
      _loading = false;
    }
  }

  @override
  void didUpdateWidget(covariant RequestQuotesEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestId != widget.requestId ||
        oldWidget.requestStatus != widget.requestStatus) {
      if (_eligible) {
        unawaited(_load());
      } else {
        setState(() {
          _loading = false;
          _quotes = const [];
          _failure = null;
        });
      }
    }
  }

  Future<void> _load({bool showLoading = true}) async {
    if (mounted && showLoading) {
      setState(() {
        _loading = true;
        _failure = null;
      });
    }
    try {
      final page = await widget.quoteRepository.fetchRequestQuotes(
        widget.requestId,
        limit: 50,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _quotes = page.items;
        _failure = null;
      });
    } on QuoteFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _failure = failure;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _failure = const QuoteFailure.unknown();
      });
    }
  }

  Future<void> _open() async {
    await context.push(
      RoutePaths.requestQuotes.replaceFirst(':id', widget.requestId),
    );
    if (mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_eligible) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final accepted = _quotes.any((quote) => quote.isAccepted);
    final pendingRevision = _quotes.any((quote) => quote.isPendingRevision);

    return Card(
      key: const ValueKey('request-quotes-entry'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.request_quote_outlined, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.requestQuotesTitle,
                    style: textTheme.titleMedium,
                  ),
                ),
                if (_loading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (!_loading && _failure != null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.requestDetailQuotesLoadFailed,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('request-quotes-entry-retry'),
                    onPressed: () => unawaited(_load()),
                    child: Text(l10n.quoteRetry),
                  ),
                ],
              )
            else if (!_loading)
              Text(
                l10n.requestDetailQuotesCount(count: _quotes.length),
                key: const ValueKey('request-quotes-entry-count'),
                style: textTheme.bodyMedium,
              ),
            if (!_loading && _failure == null && pendingRevision) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.requestDetailRevisionPending,
                key: const ValueKey('request-quotes-entry-revision-pending'),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('request-quotes-open'),
              onPressed: () => unawaited(_open()),
              child: Text(
                accepted
                    ? l10n.requestDetailAcceptedQuotes
                    : l10n.requestDetailCompareQuotes,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
