import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../shop/domain/shop_failure.dart';
import '../../../shop/domain/shop_repository.dart';
import '../../../shop/presentation/shop_failure_messages.dart';
import '../../domain/quote_failure.dart';
import '../../domain/quote_models.dart';
import '../../domain/quote_repository.dart';
import '../bloc/shop_quote_form_cubit.dart';
import '../bloc/shop_quote_form_state.dart';
import '../quote_failure_messages.dart';
import '../quote_formatters.dart';
import '../widgets/quote_widgets.dart';

/// Shared create/revision estimate form for an active owned shop.
///
/// Submission is explicit; terms cannot be edited after submission, so changes
/// are submitted as a revision with a mandatory reason.
class ShopQuoteFormPage extends StatefulWidget {
  const ShopQuoteFormPage.create({
    super.key,
    required this.requestId,
    required this.shopRepository,
    required this.quoteRepository,
  }) : quoteId = null,
       isRevision = false;

  const ShopQuoteFormPage.revise({
    super.key,
    required this.quoteId,
    required this.shopRepository,
    required this.quoteRepository,
  }) : requestId = null,
       isRevision = true;

  final String? requestId;
  final String? quoteId;
  final bool isRevision;
  final ShopRepository shopRepository;
  final QuoteRepository quoteRepository;

  @override
  State<ShopQuoteFormPage> createState() => _ShopQuoteFormPageState();
}

enum _PrefetchStatus { loading, ready, failure }

class _ShopQuoteFormPageState extends State<ShopQuoteFormPage> {
  static final RegExp _digits = RegExp(r'^\d+$');
  static const int _maxCost = 1000000000;
  static const int _maxTotal = 2147483647;

  final TextEditingController _labour = TextEditingController();
  final TextEditingController _parts = TextEditingController();
  final TextEditingController _daysMin = TextEditingController();
  final TextEditingController _daysMax = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _warrantyDays = TextEditingController();
  final TextEditingController _warrantyText = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _conditions = TextEditingController();
  final TextEditingController _reason = TextEditingController();

  _PrefetchStatus _status = _PrefetchStatus.loading;
  Object? _loadFailure;
  String _deviceLabel = '';
  String _problemLabel = '';
  String _areaLabel = '';
  PartQuality? _quality;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_prefetch());
  }

  @override
  void dispose() {
    _labour.dispose();
    _parts.dispose();
    _daysMin.dispose();
    _daysMax.dispose();
    _expiry.dispose();
    _warrantyDays.dispose();
    _warrantyText.dispose();
    _notes.dispose();
    _conditions.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _prefetch() async {
    if (mounted) {
      setState(() {
        _status = _PrefetchStatus.loading;
        _loadFailure = null;
      });
    }
    try {
      if (widget.isRevision) {
        await _prefetchRevision();
      } else {
        await _prefetchRequest();
      }
    } on QuoteFailure catch (failure) {
      if (mounted) {
        setState(() {
          _status = _PrefetchStatus.failure;
          _loadFailure = failure;
        });
      }
    } on ShopFailure catch (failure) {
      if (mounted) {
        setState(() {
          _status = _PrefetchStatus.failure;
          _loadFailure = failure;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _status = _PrefetchStatus.failure;
          _loadFailure = const QuoteFailure.unknown();
        });
      }
    }
  }

  Future<void> _prefetchRequest() async {
    final request = await widget.shopRepository.fetchRequest(widget.requestId!);
    if (!mounted) {
      return;
    }
    _deviceLabel = request.deviceLabel;
    _problemLabel = request.problemLabel;
    _areaLabel = request.areaLabel;
    setState(() => _status = _PrefetchStatus.ready);
  }

  Future<void> _prefetchRevision() async {
    final quote = await widget.quoteRepository.fetchShopQuote(widget.quoteId!);
    if (!mounted) {
      return;
    }
    if (!quote.canRevise) {
      setState(() {
        _status = _PrefetchStatus.failure;
        _loadFailure = const QuoteFailure.notAcceptable();
      });
      return;
    }
    final request = quote.request;
    _deviceLabel = request.deviceLabel;
    _problemLabel = request.problemLabel;
    _areaLabel = request.areaLabel;
    _fillController(_labour, quote.labourCostNpr.toString());
    _fillController(_parts, quote.partsCostNpr.toString());
    _fillController(_daysMin, quote.estimatedDaysMin.toString());
    _fillController(_daysMax, quote.estimatedDaysMax.toString());
    _fillController(_expiry, _remainingExpiryDays(quote.expiresAt).toString());
    _fillController(
      _warrantyDays,
      quote.warrantyDays == null ? '' : quote.warrantyDays.toString(),
    );
    _fillController(_warrantyText, quote.warrantyText ?? '');
    _fillController(_notes, quote.notes ?? '');
    _fillController(_conditions, quote.conditions ?? '');
    _quality = quote.partQuality;
    setState(() => _status = _PrefetchStatus.ready);
  }

  void _fillController(TextEditingController controller, String value) {
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
  }

  int _remainingExpiryDays(DateTime expiresAt) {
    final seconds = expiresAt.difference(DateTime.now().toUtc()).inSeconds;
    final days = (seconds / Duration.secondsPerDay).ceil();
    return days.clamp(minQuoteExpiryDays, maxQuoteExpiryDays);
  }

  String? _errorFor(AppLocalizations l10n, String key) => _errors[key];

  int? _parseWhole(String raw, {required int min, required int max}) {
    final trimmed = raw.trim();
    if (!_digits.hasMatch(trimmed)) {
      return null;
    }
    final value = int.tryParse(trimmed);
    if (value == null || value < min || value > max) {
      return null;
    }
    return value;
  }

  int? _previewCost(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 0;
    }
    return _parseWhole(trimmed, min: 0, max: _maxCost);
  }

  void _onFieldChanged() {
    if (_errors.isNotEmpty) {
      // Field errors clear when the shop edits so stale messages do not pile up.
      setState(() => _errors = const {});
      return;
    }
    setState(() {});
  }

  QuoteCreateInput? _validate(AppLocalizations l10n) {
    final errors = <String, String>{};
    final labour = _parseWhole(_labour.text, min: 0, max: _maxCost);
    if (_labour.text.trim().isEmpty) {
      errors['labour'] = l10n.shopQuoteFormCostRequired;
    } else if (labour == null) {
      errors['labour'] = l10n.shopQuoteFormCostInvalid;
    }

    final parts = _parseWhole(_parts.text, min: 0, max: _maxCost);
    if (_parts.text.trim().isEmpty) {
      errors['parts'] = l10n.shopQuoteFormCostRequired;
    } else if (parts == null) {
      errors['parts'] = l10n.shopQuoteFormCostInvalid;
    } else if (labour != null && labour + parts > _maxTotal) {
      errors['total'] = l10n.shopQuoteFormTotalTooLarge;
    }

    final quality = _quality;
    if (quality == null) {
      errors['quality'] = l10n.shopQuoteFormQualityRequired;
    }

    final minDays = _parseWhole(_daysMin.text, min: 1, max: 365);
    if (minDays == null) {
      errors['daysMin'] = l10n.shopQuoteFormDaysInvalid;
    }
    final maxDays = _parseWhole(_daysMax.text, min: 1, max: 365);
    if (maxDays == null) {
      errors['daysMax'] = l10n.shopQuoteFormDaysInvalid;
    }
    if (minDays != null && maxDays != null && maxDays < minDays) {
      errors['daysRange'] = l10n.shopQuoteFormDaysRangeInvalid;
    }

    final expiry = _parseWhole(
      _expiry.text,
      min: minQuoteExpiryDays,
      max: maxQuoteExpiryDays,
    );
    if (expiry == null) {
      errors['expiry'] = l10n.shopQuoteFormExpiryInvalid;
    }

    int? warrantyDays;
    final warrantyRaw = _warrantyDays.text.trim();
    if (warrantyRaw.isNotEmpty) {
      warrantyDays = _parseWhole(warrantyRaw, min: 0, max: 3650);
      if (warrantyDays == null) {
        errors['warrantyDays'] = l10n.shopQuoteFormWarrantyDaysInvalid;
      }
    }

    final warrantyText = _warrantyText.text.trim();
    if (warrantyText.length > 500) {
      errors['warrantyText'] = l10n.shopQuoteFormWarrantyTextTooLong;
    }
    final notes = _notes.text.trim();
    if (notes.length > 1000) {
      errors['notes'] = l10n.shopQuoteFormOptionalTooLong;
    }
    final conditions = _conditions.text.trim();
    if (conditions.length > 1000) {
      errors['conditions'] = l10n.shopQuoteFormOptionalTooLong;
    }

    final reason = _reason.text.trim();
    if (widget.isRevision) {
      if (reason.isEmpty) {
        errors['reason'] = l10n.shopQuoteFormReasonRequired;
      } else if (reason.length > 500) {
        errors['reason'] = l10n.shopQuoteFormReasonTooLong;
      }
    }

    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return null;
    }

    return QuoteCreateInput(
      labourCostNpr: labour!,
      partsCostNpr: parts!,
      partQuality: quality!,
      estimatedDaysMin: minDays!,
      estimatedDaysMax: maxDays!,
      expiresInDays: expiry!,
      warrantyDays: warrantyDays,
      warrantyText: warrantyText.isEmpty ? null : warrantyText,
      notes: notes.isEmpty ? null : notes,
      conditions: conditions.isEmpty ? null : conditions,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final input = _validate(l10n);
    if (input == null) {
      return;
    }
    final cubit = context.read<ShopQuoteFormCubit>();
    final saved = widget.isRevision
        ? await cubit.revise(
            quoteId: widget.quoteId!,
            input: input,
            reason: _reason.text.trim(),
          )
        : await cubit.submit(requestId: widget.requestId!, input: input);
    if (!mounted || saved == null) {
      return;
    }
    if (context.canPop()) {
      context.pop(saved);
    } else {
      context.go(RoutePaths.shopQuoteDetail.replaceFirst(':id', saved.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formState = context.watch<ShopQuoteFormCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isRevision
              ? l10n.shopQuoteFormTitleRevision
              : l10n.shopQuoteFormTitleNew,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (_status) {
              _PrefetchStatus.loading => Center(
                key: const ValueKey('shop-quote-form-loading'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.shopQuoteFormLoading),
                  ],
                ),
              ),
              _PrefetchStatus.failure => _FormMessage(
                title: l10n.shopQuoteFormLoadFailedTitle,
                message: _loadFailureMessage(l10n),
                buttonKey: const ValueKey('shop-quote-form-retry'),
                buttonLabel: l10n.quoteRetry,
                onPressed: () => unawaited(_prefetch()),
              ),
              _PrefetchStatus.ready => _buildForm(context, l10n, formState),
            },
          ),
        ),
      ),
    );
  }

  String _loadFailureMessage(AppLocalizations l10n) {
    final failure = _loadFailure;
    if (failure is QuoteFailure) {
      return quoteFailureMessage(l10n, failure);
    }
    if (failure is ShopFailure) {
      return shopFailureMessage(l10n, failure);
    }
    return l10n.quoteUnknownError;
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations l10n,
    ShopQuoteFormState formState,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isSaving = formState.isSaving;
    final labourPreview = _previewCost(_labour.text);
    final partsPreview = _previewCost(_parts.text);
    final liveTotal = labourPreview == null || partsPreview == null
        ? null
        : labourPreview + partsPreview;
    final device = _deviceLabel.isEmpty
        ? l10n.shopQuotesRequestFallbackDevice
        : _deviceLabel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        if (formState.failure != null) ...[
          _ErrorBanner(
            key: const ValueKey('shop-quote-form-error'),
            message: quoteFailureMessage(l10n, formState.failure!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (widget.isRevision) ...[
          _InfoNote(
            key: const ValueKey('shop-quote-form-revision-note'),
            icon: Icons.published_with_changes_outlined,
            message: l10n.shopQuoteFormRevisionNote,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _InfoPanel(message: l10n.shopQuoteFormIntro),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteFormRequestTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          key: const ValueKey('shop-quote-form-request-card'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestDeviceLabel,
                  value: device,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestProblemLabel,
                  value: _problemLabel.isEmpty
                      ? l10n.requestsNoProblem
                      : _problemLabel,
                ),
                const SizedBox(height: AppSpacing.sm),
                QuoteDetailRow(
                  label: l10n.shopQuoteDetailRequestAreaLabel,
                  value: _areaLabel.isEmpty ? l10n.requestsNoArea : _areaLabel,
                ),
              ],
            ),
          ),
        ),
        if (widget.isRevision) ...[
          const SizedBox(height: AppSpacing.lg),
          _FieldLabel(l10n.shopQuoteFormReasonLabel),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            key: const ValueKey('shop-quote-reason-field'),
            controller: _reason,
            enabled: !isSaving,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _onFieldChanged(),
            decoration: InputDecoration(
              hintText: l10n.shopQuoteFormReasonHint,
              errorText: _errorFor(l10n, 'reason'),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteFormCostsTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('shop-quote-labour-field'),
          controller: _labour,
          enabled: !isSaving,
          keyboardType: TextInputType.number,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormLabourLabel,
            errorText: _errorFor(l10n, 'labour'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('shop-quote-parts-field'),
          controller: _parts,
          enabled: !isSaving,
          keyboardType: TextInputType.number,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormPartsLabel,
            errorText: _errorFor(l10n, 'parts'),
          ),
        ),
        if (liveTotal != null) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.shopQuoteFormTotalPreview(amount: formatNpr(liveTotal)),
              key: const ValueKey('shop-quote-total-preview'),
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        if (_errors['total'] != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _errors['total']!,
            key: const ValueKey('shop-quote-total-error'),
            style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _FieldLabel(l10n.shopQuoteFormQualityLabel),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final quality in PartQuality.values)
              ChoiceChip(
                key: ValueKey('shop-quote-quality-${quality.apiValue}'),
                label: Text(partQualityLabel(l10n, quality)),
                selected: _quality == quality,
                onSelected: isSaving
                    ? null
                    : (_) => setState(() {
                        _quality = quality;
                        final updated = Map<String, String>.of(_errors)
                          ..remove('quality');
                        _errors = updated;
                      }),
              ),
          ],
        ),
        if (_errors['quality'] != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _errors['quality']!,
            key: const ValueKey('shop-quote-quality-error'),
            style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteFormTimingTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('shop-quote-days-min-field'),
                controller: _daysMin,
                enabled: !isSaving,
                keyboardType: TextInputType.number,
                onChanged: (_) => _onFieldChanged(),
                decoration: InputDecoration(
                  labelText: l10n.shopQuoteFormDaysMinLabel,
                  errorText: _errorFor(l10n, 'daysMin'),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                key: const ValueKey('shop-quote-days-max-field'),
                controller: _daysMax,
                enabled: !isSaving,
                keyboardType: TextInputType.number,
                onChanged: (_) => _onFieldChanged(),
                decoration: InputDecoration(
                  labelText: l10n.shopQuoteFormDaysMaxLabel,
                  errorText: _errorFor(l10n, 'daysMax'),
                ),
              ),
            ),
          ],
        ),
        if (_errors['daysRange'] != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _errors['daysRange']!,
            key: const ValueKey('shop-quote-days-range-error'),
            style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('shop-quote-expiry-field'),
          controller: _expiry,
          enabled: !isSaving,
          keyboardType: TextInputType.number,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormExpiryLabel,
            helperText: l10n.shopQuoteFormExpiryHelper,
            errorText: _errorFor(l10n, 'expiry'),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const ValueKey('shop-quote-warranty-days-field'),
          controller: _warrantyDays,
          enabled: !isSaving,
          keyboardType: TextInputType.number,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormWarrantyDaysLabel,
            errorText: _errorFor(l10n, 'warrantyDays'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('shop-quote-warranty-text-field'),
          controller: _warrantyText,
          enabled: !isSaving,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormWarrantyTextLabel,
            errorText: _errorFor(l10n, 'warrantyText'),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.shopQuoteFormOptionalTitle, style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('shop-quote-notes-field'),
          controller: _notes,
          enabled: !isSaving,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormNotesLabel,
            hintText: l10n.shopQuoteFormNotesHint,
            errorText: _errorFor(l10n, 'notes'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('shop-quote-conditions-field'),
          controller: _conditions,
          enabled: !isSaving,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _onFieldChanged(),
          decoration: InputDecoration(
            labelText: l10n.shopQuoteFormConditionsLabel,
            hintText: l10n.shopQuoteFormConditionsHint,
            errorText: _errorFor(l10n, 'conditions'),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          key: const ValueKey('shop-quote-form-submit'),
          onPressed: isSaving ? null : () => unawaited(_submit()),
          child: isSaving
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(l10n.shopQuoteFormSaving),
                  ],
                )
              : Text(
                  widget.isRevision
                      ? l10n.shopQuoteFormSubmitRevision
                      : l10n.shopQuoteFormSubmit,
                ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.labelLarge);
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.message});

  final String message;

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
      child: Text(
        message,
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormMessage extends StatelessWidget {
  const _FormMessage({
    required this.title,
    required this.message,
    required this.buttonKey,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String message;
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
            Icon(Icons.cloud_off_outlined, size: 44, color: colorScheme.error),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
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
