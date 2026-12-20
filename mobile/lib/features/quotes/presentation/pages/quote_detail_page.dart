import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../requests/presentation/request_formatters.dart';
import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../bloc/quote_detail_cubit.dart';
import '../bloc/quote_detail_state.dart';
import '../quote_failure_messages.dart';
import '../quote_formatters.dart';
import '../widgets/quote_status_chip.dart';
import '../widgets/quote_widgets.dart';

/// Owner-scoped customer estimate detail with acceptance, decline, revision
/// review, shop profile, and append-only history.
class QuoteDetailPage extends StatefulWidget {
  const QuoteDetailPage({super.key, required this.quoteId});

  final String quoteId;

  @override
  State<QuoteDetailPage> createState() => _QuoteDetailPageState();
}

class _QuoteDetailPageState extends State<QuoteDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<QuoteDetailCubit>().load(widget.quoteId));
  }

  Future<void> _accept(CustomerQuote quote, {required bool hasPhone}) async {
    final cubit = context.read<QuoteDetailCubit>();
    final l10n = AppLocalizations.of(context);
    final isRevision = quote.isPendingRevision;
    cubit.clearActionFailure();
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _AcceptQuoteSheet(
        isRevision: isRevision,
        hasPhone: hasPhone,
        onAccept: (sharePhone) async {
          final ok = await cubit.accept(
            quote.id,
            sharePhone: isRevision ? false : sharePhone,
          );
          if (ok) {
            return null;
          }
          return cubit.state.actionFailure ?? const QuoteFailure.unknown();
        },
      ),
    );
    if (!mounted || accepted != true) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isRevision
              ? l10n.quoteDetailRevisionApprovedSnackbar
              : l10n.quoteDetailAcceptedSnackbar,
        ),
      ),
    );
  }

  Future<void> _decline(CustomerQuote quote) async {
    final cubit = context.read<QuoteDetailCubit>();
    final l10n = AppLocalizations.of(context);
    final isRevision = quote.isPendingRevision;
    cubit.clearActionFailure();
    final declined = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _DeclineQuoteSheet(
        isRevision: isRevision,
        onDecline: (reason) async {
          final ok = await cubit.decline(quote.id, reason: reason);
          if (ok) {
            return null;
          }
          return cubit.state.actionFailure ?? const QuoteFailure.unknown();
        },
      ),
    );
    if (!mounted || declined != true) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isRevision
              ? l10n.quoteDetailRevisionDeclinedSnackbar
              : l10n.quoteDetailDeclinedSnackbar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<QuoteDetailCubit>().state;
    final cubit = context.read<QuoteDetailCubit>();
    final user = context.watch<AuthBloc>().state.user;
    final hasPhone = user?.phone?.trim().isNotEmpty == true;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quoteDetailTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (state.status) {
              QuoteDetailStatus.loading => Center(
                key: const ValueKey('quote-detail-loading'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.quoteDetailLoading),
                  ],
                ),
              ),
              QuoteDetailStatus.failure => _QuoteLoadError(
                message: state.failure == null
                    ? l10n.quoteUnknownError
                    : quoteFailureMessage(l10n, state.failure!),
                onRetry: () => unawaited(cubit.load(widget.quoteId)),
              ),
              QuoteDetailStatus.ready => _buildReady(
                context,
                l10n,
                state,
                hasPhone,
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReady(
    BuildContext context,
    AppLocalizations l10n,
    QuoteDetailState state,
    bool hasPhone,
  ) {
    final quote = state.quote!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final business = state.business;
    final area = quote.business.primaryArea;
    final supersedes = quote.supersedesQuote;
    final consentAt = quote.contactShareConsentAt;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote.business.name,
                    key: const ValueKey('quote-detail-business-name'),
                    style: textTheme.headlineSmall,
                  ),
                  if (area != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      area.label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            QuoteStatusChip(status: quote.status),
          ],
        ),
        if (quote.isPendingRevision) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoNote(
            key: const ValueKey('quote-detail-pending-revision-note'),
            icon: Icons.published_with_changes_outlined,
            message: l10n.quoteDetailPendingRevisionNote,
          ),
        ],
        if (quote.isAccepted) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoNote(
            key: const ValueKey('quote-detail-accepted-note'),
            icon: quote.sharePhone
                ? Icons.phone_in_talk_outlined
                : Icons.phone_disabled_outlined,
            message: [
              l10n.quoteDetailAcceptedNote,
              if (quote.acceptedAt != null)
                l10n.quoteDetailAcceptedAt(
                  date: formatRequestDateTime(quote.acceptedAt!),
                ),
              quote.sharePhone && consentAt != null
                  ? '${l10n.quoteDetailSharePhoneInfo} '
                        '${l10n.quoteDetailConsentGiven(date: formatRequestDateTime(consentAt))}'
                  : l10n.quoteDetailNoSharePhoneInfo,
            ].join('\n'),
          ),
        ],
        if (quote.status == QuoteStatus.declined) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoNote(
            key: const ValueKey('quote-detail-declined-note'),
            icon: Icons.cancel_outlined,
            message: l10n.quoteDetailDeclinedNote,
          ),
        ],
        if (quote.status == QuoteStatus.withdrawn ||
            quote.status == QuoteStatus.expired ||
            quote.status == QuoteStatus.closed ||
            quote.status == QuoteStatus.superseded) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoNote(
            key: const ValueKey('quote-detail-closed-note'),
            icon: Icons.info_outline,
            message: l10n.quoteDetailClosedNote,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        QuoteTermsCard(
          keyPrefix: 'customer-quote',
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
              : l10n.requestQuotesRevisionOf(
                  number: supersedes.revisionNo,
                  amount: formatNpr(supersedes.totalCostNpr),
                ),
          revisionReason: quote.revisionReason,
        ),
        if (quote.canAccept || quote.canDecline) ...[
          const SizedBox(height: AppSpacing.lg),
          if (quote.canAccept) ...[
            FilledButton(
              key: const ValueKey('quote-detail-accept'),
              onPressed: state.isBusy
                  ? null
                  : () => unawaited(_accept(quote, hasPhone: hasPhone)),
              child: state.isAccepting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      quote.isPendingRevision
                          ? l10n.quoteDetailApproveRevision
                          : l10n.quoteDetailAccept,
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (quote.canDecline)
            OutlinedButton(
              key: const ValueKey('quote-detail-decline'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
              ),
              onPressed: state.isBusy ? null : () => unawaited(_decline(quote)),
              child: state.isDeclining
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      quote.isPendingRevision
                          ? l10n.quoteDetailDeclineRevision
                          : l10n.quoteDetailDecline,
                    ),
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _InfoNote(
          key: const ValueKey('quote-detail-disclaimer'),
          icon: Icons.info_outline,
          message: l10n.quoteDetailDisclaimer,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.quoteDetailBusinessProfileTitle,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          key: const ValueKey('quote-detail-business-card'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                QuoteDetailRow(
                  label: l10n.quoteDetailBusinessLabel,
                  value: quote.business.name,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.quoteDetailShopPhoneLabel,
                  value: business?.phone ?? quote.business.phone,
                ),
                if (area != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  QuoteDetailRow(
                    label: l10n.quoteDetailAreaLabel,
                    value: area.label,
                  ),
                ],
                if (business != null) ...[
                  if (business.description?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: AppSpacing.sm),
                    QuoteDetailRow(
                      label: l10n.quoteDetailBusinessDescriptionLabel,
                      value: business.description!.trim(),
                    ),
                  ],
                  if (business.serviceAreas.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    QuoteDetailRow(
                      label: l10n.quoteDetailServiceAreasLabel,
                      value: business.serviceAreas
                          .map((item) => item.label)
                          .join(', '),
                    ),
                  ],
                  if (business.repairCategories.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    QuoteDetailRow(
                      label: l10n.quoteDetailCategoriesLabel,
                      value: business.repairCategories
                          .map((item) => item.name)
                          .join(', '),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.quoteDetailHistoryTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: QuoteHistoryTimeline(
              entries: state.history,
              emptyLabel: l10n.quoteHistoryEmpty,
            ),
          ),
        ),
      ],
    );
  }
}

class _AcceptQuoteSheet extends StatefulWidget {
  const _AcceptQuoteSheet({
    required this.isRevision,
    required this.hasPhone,
    required this.onAccept,
  });

  final bool isRevision;
  final bool hasPhone;
  final Future<QuoteFailure?> Function(bool sharePhone) onAccept;

  @override
  State<_AcceptQuoteSheet> createState() => _AcceptQuoteSheetState();
}

class _AcceptQuoteSheetState extends State<_AcceptQuoteSheet> {
  bool _sharePhone = false;
  bool _submitting = false;
  QuoteFailure? _failure;

  Future<void> _confirm() async {
    setState(() {
      _submitting = true;
      _failure = null;
    });
    final failure = await widget.onAccept(_sharePhone);
    if (!mounted) {
      return;
    }
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _submitting = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isRevision
                    ? l10n.quoteDetailAcceptTitleRevision
                    : l10n.quoteDetailAcceptTitleInitial,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.isRevision
                    ? l10n.quoteDetailAcceptBodyRevision
                    : l10n.quoteDetailAcceptBodyInitial,
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.isRevision)
                Text(
                  l10n.quoteDetailRevisionConsentNote,
                  key: const ValueKey('quote-accept-revision-consent'),
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else if (widget.hasPhone)
                CheckboxListTile(
                  key: const ValueKey('quote-accept-share-phone'),
                  value: _sharePhone,
                  onChanged: _submitting
                      ? null
                      : (value) => setState(() => _sharePhone = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l10n.quoteDetailSharePhoneToggle),
                  subtitle: Text(l10n.quoteDetailSharePhoneBody),
                )
              else
                CheckboxListTile(
                  key: const ValueKey('quote-accept-share-phone'),
                  value: false,
                  onChanged: null,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l10n.quoteDetailSharePhoneToggle),
                  subtitle: Text(
                    l10n.quoteDetailSharePhoneNoPhone,
                    key: const ValueKey('quote-accept-no-phone-note'),
                  ),
                ),
              if (_failure != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  key: const ValueKey('quote-accept-error'),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    quoteFailureMessage(l10n, _failure!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('quote-accept-cancel'),
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('quote-accept-confirm'),
                      onPressed: _submitting ? null : _confirm,
                      child: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.isRevision
                                  ? l10n.quoteDetailApproveConfirm
                                  : l10n.quoteDetailAcceptConfirm,
                            ),
                    ),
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

class _DeclineQuoteSheet extends StatefulWidget {
  const _DeclineQuoteSheet({required this.isRevision, required this.onDecline});

  final bool isRevision;
  final Future<QuoteFailure?> Function(String? reason) onDecline;

  @override
  State<_DeclineQuoteSheet> createState() => _DeclineQuoteSheetState();
}

class _DeclineQuoteSheetState extends State<_DeclineQuoteSheet> {
  final TextEditingController _reason = TextEditingController();
  bool _submitting = false;
  QuoteFailure? _failure;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() {
      _submitting = true;
      _failure = null;
    });
    final trimmed = _reason.text.trim();
    final failure = await widget.onDecline(trimmed.isEmpty ? null : trimmed);
    if (!mounted) {
      return;
    }
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _submitting = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isRevision
                    ? l10n.quoteDetailDeclineTitleRevision
                    : l10n.quoteDetailDeclineTitleInitial,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.isRevision
                    ? l10n.quoteDetailDeclineBodyRevision
                    : l10n.quoteDetailDeclineBodyInitial,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey('quote-decline-reason'),
                controller: _reason,
                enabled: !_submitting,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: l10n.quoteDetailReasonOptionalLabel,
                  hintText: l10n.quoteDetailReasonHint,
                ),
              ),
              if (_failure != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  key: const ValueKey('quote-decline-error'),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    quoteFailureMessage(l10n, _failure!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('quote-decline-cancel'),
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('quote-decline-confirm'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Theme.of(context).colorScheme.onError,
                      ),
                      onPressed: _submitting ? null : _confirm,
                      child: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.quoteDetailDeclineConfirm),
                    ),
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

class _QuoteLoadError extends StatelessWidget {
  const _QuoteLoadError({required this.message, required this.onRetry});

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
              l10n.quoteDetailLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('quote-detail-retry'),
              onPressed: onRetry,
              child: Text(l10n.quoteRetry),
            ),
          ],
        ),
      ),
    );
  }
}
