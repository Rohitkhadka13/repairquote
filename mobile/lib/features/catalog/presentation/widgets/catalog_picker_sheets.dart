import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/catalog_models.dart';
import '../bloc/catalog_cubit.dart';
import '../bloc/catalog_state.dart';
import '../catalog_failure_messages.dart';

/// Result of the model picker. A device may be listed or entered manually.
sealed class ModelPickerResult {
  const ModelPickerResult();
}

final class ModelPicked extends ModelPickerResult {
  const ModelPicked(this.model);

  final DeviceModel model;
}

final class UnlistedDevicePicked extends ModelPickerResult {
  const UnlistedDevicePicked();
}

Future<DeviceBrand?> showBrandPickerSheet({
  required BuildContext context,
  required List<DeviceBrand> brands,
  DeviceBrand? selected,
}) {
  return showModalBottomSheet<DeviceBrand>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _BrandPickerSheet(brands: brands, selected: selected),
  );
}

Future<ModelPickerResult?> showModelPickerSheet({
  required BuildContext context,
  required CatalogCubit cubit,
}) {
  return showModalBottomSheet<ModelPickerResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => BlocProvider<CatalogCubit>.value(
      value: cubit,
      child: const _ModelPickerSheet(),
    ),
  );
}

Future<District?> showDistrictPickerSheet({
  required BuildContext context,
  required List<District> districts,
  District? selected,
}) {
  return showModalBottomSheet<District>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        _DistrictPickerSheet(districts: districts, selected: selected),
  );
}

Future<Area?> showAreaPickerSheet({
  required BuildContext context,
  required List<Area> areas,
  Area? selected,
}) {
  return showModalBottomSheet<Area>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AreaPickerSheet(areas: areas, selected: selected),
  );
}

class _BrandPickerSheet extends StatefulWidget {
  const _BrandPickerSheet({required this.brands, this.selected});

  final List<DeviceBrand> brands;
  final DeviceBrand? selected;

  @override
  State<_BrandPickerSheet> createState() => _BrandPickerSheetState();
}

class _BrandPickerSheetState extends State<_BrandPickerSheet> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    final filtered = widget.brands
        .where((brand) => brand.name.toLowerCase().contains(query))
        .toList(growable: false);

    return _SheetFrame(
      key: const ValueKey('catalog-brand-sheet'),
      title: l10n.catalogBrandPickerTitle,
      search: _SheetSearchField(
        key: const ValueKey('catalog-brand-search'),
        controller: _search,
        hint: l10n.catalogBrandSearchHint,
        clearLabel: l10n.catalogSearchClear,
        onChanged: (_) => setState(() {}),
      ),
      child: filtered.isEmpty
          ? _SheetEmpty(message: l10n.catalogNoBrands)
          : ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final brand = filtered[index];
                return ListTile(
                  key: ValueKey('catalog-brand-option-${brand.id}'),
                  title: Text(brand.name),
                  trailing: brand == widget.selected
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.of(context).pop(brand),
                );
              },
            ),
    );
  }
}

class _ModelPickerSheet extends StatefulWidget {
  const _ModelPickerSheet();

  @override
  State<_ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<_ModelPickerSheet> {
  late final TextEditingController _search = TextEditingController(
    text: context.read<CatalogCubit>().state.modelQuery,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<CatalogCubit>();

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        return _SheetFrame(
          key: const ValueKey('catalog-model-sheet'),
          title: state.selectedBrand == null
              ? l10n.catalogModelPickerTitle
              : '${l10n.catalogModelPickerTitle} · ${state.selectedBrand!.name}',
          search: _SheetSearchField(
            key: const ValueKey('catalog-model-search'),
            controller: _search,
            hint: l10n.catalogModelSearchHint,
            clearLabel: l10n.catalogSearchClear,
            onChanged: cubit.searchModels,
          ),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.isModelListLimited)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    l10n.catalogModelResultsLimited,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              OutlinedButton.icon(
                key: const ValueKey('catalog-unlisted-device'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.catalogUnlistedDevice),
                onPressed: () =>
                    Navigator.of(context).pop(const UnlistedDevicePicked()),
              ),
            ],
          ),
          child: _modelBody(context, l10n, state, cubit),
        );
      },
    );
  }

  Widget _modelBody(
    BuildContext context,
    AppLocalizations l10n,
    CatalogState state,
    CatalogCubit cubit,
  ) {
    if (state.modelStatus == CatalogSectionStatus.loading &&
        state.models.isEmpty) {
      return _SheetLoading(message: l10n.catalogModelsLoading);
    }

    if (state.modelStatus == CatalogSectionStatus.failure) {
      final failure = state.modelFailure;
      return _SheetError(
        message: failure == null
            ? l10n.catalogModelLoadError
            : catalogFailureMessage(l10n, failure),
        retryLabel: l10n.catalogRetry,
        onRetry: cubit.retryModels,
      );
    }

    if (state.models.isEmpty) {
      return _SheetEmpty(
        message: state.modelQuery.trim().isEmpty
            ? l10n.catalogNoModelsForBrand
            : l10n.catalogNoModels,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: state.models.length,
      itemBuilder: (context, index) {
        final model = state.models[index];
        final selected = state.selectedModel == model;
        return ListTile(
          key: ValueKey('catalog-model-option-${model.id}'),
          title: Text(model.name),
          subtitle: model.releaseYear == null
              ? null
              : Text(l10n.catalogReleaseYear(year: '${model.releaseYear}')),
          trailing: selected ? const Icon(Icons.check) : null,
          onTap: () => Navigator.of(context).pop(ModelPicked(model)),
        );
      },
    );
  }
}

class _DistrictPickerSheet extends StatelessWidget {
  const _DistrictPickerSheet({required this.districts, this.selected});

  final List<District> districts;
  final District? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _SheetFrame(
      key: const ValueKey('catalog-district-sheet'),
      title: l10n.catalogDistrictPickerTitle,
      child: districts.isEmpty
          ? _SheetEmpty(message: l10n.catalogNoDistricts)
          : ListView.builder(
              shrinkWrap: true,
              itemCount: districts.length,
              itemBuilder: (context, index) {
                final district = districts[index];
                return ListTile(
                  key: ValueKey('catalog-district-option-${district.id}'),
                  title: Text(district.name),
                  trailing: district == selected
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.of(context).pop(district),
                );
              },
            ),
    );
  }
}

class _AreaPickerSheet extends StatelessWidget {
  const _AreaPickerSheet({required this.areas, this.selected});

  final List<Area> areas;
  final Area? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _SheetFrame(
      key: const ValueKey('catalog-area-sheet'),
      title: l10n.catalogAreaPickerTitle,
      child: areas.isEmpty
          ? _SheetEmpty(message: l10n.catalogNoAreas)
          : ListView.builder(
              shrinkWrap: true,
              itemCount: areas.length,
              itemBuilder: (context, index) {
                final area = areas[index];
                return ListTile(
                  key: ValueKey('catalog-area-option-${area.id}'),
                  title: Text(area.name),
                  trailing: area == selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(context).pop(area),
                );
              },
            ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.search,
    this.footer,
  });

  final String title;
  final Widget child;
  final Widget? search;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (search != null) ...[
              const SizedBox(height: AppSpacing.md),
              search!,
            ],
            const SizedBox(height: AppSpacing.md),
            Flexible(child: child),
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.md),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _SheetSearchField extends StatelessWidget {
  const _SheetSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: clearLabel,
              icon: const Icon(Icons.close),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            );
          },
        ),
      ),
    );
  }
}

class _SheetLoading extends StatelessWidget {
  const _SheetLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _SheetEmpty extends StatelessWidget {
  const _SheetEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}

class _SheetError extends StatelessWidget {
  const _SheetError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
