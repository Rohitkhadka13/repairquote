import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/catalog_failure.dart';
import '../bloc/catalog_cubit.dart';
import '../bloc/catalog_state.dart';
import '../catalog_failure_messages.dart';
import '../widgets/catalog_picker_sheets.dart';
import '../widgets/catalog_selector_tile.dart';

/// Authenticated device, problem, and area selection for a repair request.
///
/// The selection stays local; submission arrives with the request stage.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<CatalogCubit>().state;

    return Scaffold(
      key: const ValueKey('catalog-page'),
      appBar: AppBar(title: Text(l10n.catalogTitle)),
      body: SafeArea(
        child: switch (state.loadStatus) {
          CatalogLoadStatus.initial || CatalogLoadStatus.loading =>
            _InitialLoading(message: l10n.catalogLoading),
          CatalogLoadStatus.failure => _LoadError(
            failure: state.loadFailure,
            onRetry: context.read<CatalogCubit>().load,
          ),
          CatalogLoadStatus.ready => _CatalogBody(state: state),
        },
      ),
    );
  }
}

class _CatalogBody extends StatelessWidget {
  const _CatalogBody({required this.state});

  final CatalogState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<CatalogCubit>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Text(
              l10n.catalogSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(
              icon: Icons.smartphone_outlined,
              title: l10n.catalogDeviceSectionTitle,
              body: l10n.catalogDeviceSectionBody,
            ),
            const SizedBox(height: AppSpacing.md),
            CatalogSelectorTile(
              key: const ValueKey('catalog-brand-tile'),
              label: l10n.catalogBrandLabel,
              hint: l10n.catalogBrandHint,
              icon: Icons.sell_outlined,
              value: state.selectedBrand?.name,
              onTap: () => _pickBrand(context, cubit),
            ),
            const SizedBox(height: AppSpacing.sm),
            CatalogSelectorTile(
              key: const ValueKey('catalog-model-tile'),
              label: l10n.catalogModelLabel,
              hint: state.selectedBrand == null
                  ? l10n.catalogModelHint
                  : l10n.catalogModelChoose,
              icon: Icons.devices_other_outlined,
              value: _modelTileValue(l10n, state),
              isLoading:
                  state.modelStatus == CatalogSectionStatus.loading &&
                  state.selectedModel == null,
              onTap: state.selectedBrand == null
                  ? null
                  : () => _pickModel(context, cubit),
            ),
            if (state.isCustomDevice) ...[
              const SizedBox(height: AppSpacing.md),
              _CustomDeviceField(
                key: const ValueKey('catalog-custom-device-field'),
                initialValue: state.customDeviceLabel,
                label: l10n.catalogCustomDeviceLabel,
                hint: l10n.catalogCustomDeviceHint,
                helper: l10n.catalogCustomDeviceHelper,
                onChanged: cubit.updateCustomDeviceLabel,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('catalog-use-listed-device'),
                  onPressed: cubit.useListedDevice,
                  child: Text(l10n.catalogUseListedDevice),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(
              icon: Icons.build_outlined,
              title: l10n.catalogProblemSectionTitle,
              body: l10n.catalogProblemSectionBody,
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.repairCategories.isEmpty)
              Text(l10n.catalogNoCategories)
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final category in state.repairCategories)
                    ChoiceChip(
                      key: ValueKey('catalog-category-${category.slug}'),
                      label: Text(category.name),
                      selected: state.selectedCategory == category,
                      onSelected: (_) => cubit.selectCategory(category),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(
              icon: Icons.place_outlined,
              title: l10n.catalogAreaSectionTitle,
              body: l10n.catalogAreaSectionBody,
            ),
            const SizedBox(height: AppSpacing.md),
            CatalogSelectorTile(
              key: const ValueKey('catalog-district-tile'),
              label: l10n.catalogDistrictLabel,
              hint: l10n.catalogDistrictHint,
              icon: Icons.map_outlined,
              value: state.selectedDistrict?.name,
              onTap: () => _pickDistrict(context, cubit, state),
            ),
            const SizedBox(height: AppSpacing.sm),
            CatalogSelectorTile(
              key: const ValueKey('catalog-area-tile'),
              label: l10n.catalogAreaLabel,
              hint: state.selectedDistrict == null
                  ? l10n.catalogAreaHint
                  : l10n.catalogAreaChoose,
              icon: Icons.location_on_outlined,
              value: state.selectedArea?.name,
              isLoading:
                  state.areaStatus == CatalogSectionStatus.loading &&
                  state.selectedDistrict != null,
              onTap:
                  state.selectedDistrict == null ||
                      state.areaStatus == CatalogSectionStatus.loading
                  ? null
                  : () => _pickArea(context, cubit, state),
            ),
            if (state.areaStatus == CatalogSectionStatus.failure) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      state.areaFailure == null
                          ? l10n.catalogAreaLoadError
                          : catalogFailureMessage(l10n, state.areaFailure!),
                      style: textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('catalog-area-retry'),
                    onPressed: cubit.retryAreas,
                    child: Text(l10n.catalogRetry),
                  ),
                ],
              ),
            ],
            if (state.areaStatus == CatalogSectionStatus.empty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.catalogNoAreas, style: textTheme.bodySmall),
            ],
            const SizedBox(height: AppSpacing.xl),
            _SelectionSummary(state: state),
            const SizedBox(height: AppSpacing.md),
            if (state.hasSelection)
              OutlinedButton(
                key: const ValueKey('catalog-clear-selection'),
                onPressed: cubit.clearSelection,
                child: Text(l10n.catalogClearSelection),
              ),
          ],
        ),
      ),
    );
  }

  String? _modelTileValue(AppLocalizations l10n, CatalogState state) {
    if (state.isCustomDevice) {
      return state.customDeviceLabel.trim().isEmpty
          ? l10n.catalogUnlistedDevice
          : state.customDeviceLabel.trim();
    }
    final model = state.selectedModel;
    if (model == null) {
      return null;
    }
    return '${model.brandName} ${model.name}';
  }

  Future<void> _pickBrand(BuildContext context, CatalogCubit cubit) async {
    final brand = await showBrandPickerSheet(
      context: context,
      brands: state.brands,
      selected: state.selectedBrand,
    );
    if (brand != null) {
      await cubit.selectBrand(brand);
    }
  }

  Future<void> _pickModel(BuildContext context, CatalogCubit cubit) async {
    final result = await showModelPickerSheet(context: context, cubit: cubit);
    switch (result) {
      case ModelPicked(:final model):
        cubit.selectModel(model);
      case UnlistedDevicePicked():
        cubit.useCustomDevice();
      case null:
        break;
    }
  }

  Future<void> _pickDistrict(
    BuildContext context,
    CatalogCubit cubit,
    CatalogState state,
  ) async {
    final district = await showDistrictPickerSheet(
      context: context,
      districts: state.districts,
      selected: state.selectedDistrict,
    );
    if (district != null) {
      await cubit.selectDistrict(district);
    }
  }

  Future<void> _pickArea(
    BuildContext context,
    CatalogCubit cubit,
    CatalogState state,
  ) async {
    final area = await showAreaPickerSheet(
      context: context,
      areas: state.areas,
      selected: state.selectedArea,
    );
    if (area != null) {
      cubit.selectArea(area);
    }
  }
}

class _InitialLoading extends StatelessWidget {
  const _InitialLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('catalog-loading'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.failure, required this.onRetry});

  final CatalogFailure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      key: const ValueKey('catalog-load-error'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 40,
                color: colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.catalogLoadFailedTitle,
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                failure == null
                    ? l10n.catalogUnknownError
                    : catalogFailureMessage(l10n, failure!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const ValueKey('catalog-retry'),
                onPressed: onRetry,
                child: Text(l10n.catalogRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                body,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomDeviceField extends StatefulWidget {
  const _CustomDeviceField({
    super.key,
    required this.initialValue,
    required this.label,
    required this.hint,
    required this.helper,
    required this.onChanged,
  });

  final String initialValue;
  final String label;
  final String hint;
  final String helper;
  final ValueChanged<String> onChanged;

  @override
  State<_CustomDeviceField> createState() => _CustomDeviceFieldState();
}

class _CustomDeviceFieldState extends State<_CustomDeviceField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void didUpdateWidget(covariant _CustomDeviceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.initialValue,
        selection: TextSelection.collapsed(offset: widget.initialValue.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLength: 120,
      textCapitalization: TextCapitalization.words,
      inputFormatters: [LengthLimitingTextInputFormatter(120)],
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helper,
        counterText: '',
      ),
      onChanged: widget.onChanged,
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({required this.state});

  final CatalogState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final empty = l10n.catalogSelectionEmpty;

    return Card(
      key: const ValueKey('catalog-summary'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.catalogSelectionTitle, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            _SummaryRow(
              label: l10n.catalogSelectionDevice,
              value: state.deviceLabel.isEmpty ? empty : state.deviceLabel,
            ),
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: l10n.catalogSelectionProblem,
              value: state.selectedCategory?.name ?? empty,
            ),
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: l10n.catalogSelectionArea,
              value: state.areaLabel.isEmpty ? empty : state.areaLabel,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.catalogSelectionNote,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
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
