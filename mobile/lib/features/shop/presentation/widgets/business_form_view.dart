import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../../catalog/presentation/catalog_failure_messages.dart';
import '../../../catalog/presentation/widgets/catalog_picker_sheets.dart';
import '../../../catalog/presentation/widgets/catalog_selector_tile.dart';
import '../../domain/shop_failure.dart';
import '../../domain/shop_models.dart';
import '../bloc/shop_form_cubit.dart';
import '../bloc/shop_form_state.dart';
import '../shop_failure_messages.dart';

typedef ShopFormSubmit =
    Future<bool> Function({
      required ShopBusinessInput input,
      required List<String> serviceAreaIds,
      required List<String> repairCategoryIds,
    });

/// Shared shop onboarding and profile edit form.
///
/// Expects a [ShopFormCubit] above it for catalogue options and selections.
class BusinessFormView extends StatefulWidget {
  const BusinessFormView({
    super.key,
    required this.onSubmit,
    required this.isSaving,
    required this.submitLabel,
    required this.savingLabel,
    this.existing,
    this.saveFailure,
  });

  final ShopFormSubmit onSubmit;
  final bool isSaving;
  final String submitLabel;
  final String savingLabel;
  final BusinessProfile? existing;
  final ShopFailure? saveFailure;

  @override
  State<BusinessFormView> createState() => _BusinessFormViewState();
}

class _BusinessFormViewState extends State<BusinessFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.existing?.phone ?? '',
  );
  late final TextEditingController _addressLine = TextEditingController(
    text: widget.existing?.location?.addressLine ?? '',
  );
  late final TextEditingController _landmark = TextEditingController(
    text: widget.existing?.location?.landmark ?? '',
  );
  bool _showSelectionErrors = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _phone.dispose();
    _addressLine.dispose();
    _landmark.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context);
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return l10n.shopFormNameRequired;
    }
    if (name.length > 120) {
      return l10n.shopFormNameTooLong;
    }
    return null;
  }

  String? _validateDescription(String? value) {
    final l10n = AppLocalizations.of(context);
    if ((value?.trim().length ?? 0) > 1000) {
      return l10n.shopFormDescriptionTooLong;
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final l10n = AppLocalizations.of(context);
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n.fieldRequired;
    }
    final compact = trimmed.replaceAll(RegExp(r'[\s\-().]'), '');
    if (compact.startsWith('+977')) {
      return RegExp(r'^\+9779[6-8]\d{8}$').hasMatch(compact)
          ? null
          : l10n.shopFormPhoneInvalid;
    }
    if (compact.startsWith('+')) {
      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(compact)
          ? null
          : l10n.shopFormPhoneInvalid;
    }
    final nepalDigits = compact.startsWith('977') && compact.length == 13
        ? compact
        : compact.startsWith('0') && compact.length == 11
        ? compact
        : compact.length == 10 && compact.startsWith('9')
        ? compact
        : null;
    if (nepalDigits != null && RegExp(r'^\d+$').hasMatch(nepalDigits)) {
      return null;
    }
    return l10n.shopFormPhoneInvalid;
  }

  Future<void> _pickDistrict() async {
    final cubit = context.read<ShopFormCubit>();
    final state = cubit.state;
    final district = await showDistrictPickerSheet(
      context: context,
      districts: state.districts,
      selected: state.primaryDistrict,
    );
    if (district != null) {
      cubit.selectPrimaryDistrict(district.id);
    }
  }

  Future<void> _pickArea() async {
    final cubit = context.read<ShopFormCubit>();
    final state = cubit.state;
    if (state.primaryDistrict == null || state.primaryAreas.isEmpty) {
      return;
    }
    final area = await showAreaPickerSheet(
      context: context,
      areas: state.primaryAreas,
      selected: state.primaryArea,
    );
    if (area != null) {
      cubit.selectPrimaryArea(area.id);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showSelectionErrors = true);
    final state = context.read<ShopFormCubit>().state;
    final primary = state.primaryArea;
    if (!formValid ||
        primary == null ||
        state.serviceAreaIds.isEmpty ||
        state.repairCategoryIds.isEmpty) {
      return;
    }

    final serviceAreaIds = [...state.serviceAreaIds];
    if (!serviceAreaIds.contains(primary.id)) {
      serviceAreaIds.insert(0, primary.id);
    }
    String? optional(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    await widget.onSubmit(
      input: ShopBusinessInput(
        name: _name.text.trim(),
        description: optional(_description),
        phone: _phone.text.trim(),
        areaId: primary.id,
        addressLine: optional(_addressLine),
        landmark: optional(_landmark),
      ),
      serviceAreaIds: serviceAreaIds,
      repairCategoryIds: [...state.repairCategoryIds],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<ShopFormCubit>().state;
    final cubit = context.read<ShopFormCubit>();

    if (state.status == ShopFormCatalogStatus.loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          key: const ValueKey('shop-form-catalog-loading'),
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.shopFormCatalogLoading, textAlign: TextAlign.center),
          ],
        ),
      );
    }

    if (state.status == ShopFormCatalogStatus.failure) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          key: const ValueKey('shop-form-catalog-failure'),
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.shopFormCatalogFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              state.failure == null
                  ? l10n.shopUnknownError
                  : catalogFailureMessage(l10n, state.failure!),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('shop-form-catalog-retry'),
              onPressed: () => unawaited(cubit.load(existing: widget.existing)),
              child: Text(l10n.shopRetry),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final areasByDistrict = <String, List<Area>>{};
    for (final area in state.areas) {
      areasByDistrict.putIfAbsent(area.districtId, () => []).add(area);
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('shop-name-field'),
            controller: _name,
            enabled: !widget.isSaving,
            textInputAction: TextInputAction.next,
            validator: _validateName,
            decoration: InputDecoration(
              labelText: l10n.shopFormNameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            key: const ValueKey('shop-description-field'),
            controller: _description,
            enabled: !widget.isSaving,
            minLines: 2,
            maxLines: 4,
            validator: _validateDescription,
            decoration: InputDecoration(
              labelText: l10n.shopFormDescriptionLabel,
              helperText: l10n.shopFormDescriptionHelper,
              helperMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            key: const ValueKey('shop-phone-field'),
            controller: _phone,
            enabled: !widget.isSaving,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: _validatePhone,
            decoration: InputDecoration(
              labelText: l10n.shopFormPhoneLabel,
              helperText: l10n.shopFormPhoneHelper,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionCard(
            title: l10n.shopFormPrimaryAreaTitle,
            body: l10n.shopFormPrimaryAreaBody,
            children: [
              CatalogSelectorTile(
                key: const ValueKey('shop-district-tile'),
                label: l10n.shopFormDistrictLabel,
                value: state.primaryDistrict?.name,
                hint: l10n.shopFormDistrictHint,
                icon: Icons.location_city_outlined,
                onTap: widget.isSaving
                    ? null
                    : () => unawaited(_pickDistrict()),
              ),
              const SizedBox(height: AppSpacing.md),
              CatalogSelectorTile(
                key: const ValueKey('shop-area-tile'),
                label: l10n.shopFormAreaLabel,
                value: state.primaryArea?.name,
                hint: state.primaryDistrict == null
                    ? l10n.shopFormAreaHint
                    : l10n.shopFormAreaChooseHint,
                icon: Icons.place_outlined,
                onTap:
                    widget.isSaving ||
                        state.primaryDistrict == null ||
                        state.primaryAreas.isEmpty
                    ? null
                    : () => unawaited(_pickArea()),
              ),
              if (_showSelectionErrors && state.primaryArea == null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.shopFormPrimaryAreaRequired,
                  key: const ValueKey('shop-area-error'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const ValueKey('shop-address-field'),
                controller: _addressLine,
                enabled: !widget.isSaving,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.shopFormAddressLabel,
                  hintText: l10n.shopFormAddressHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const ValueKey('shop-landmark-field'),
                controller: _landmark,
                enabled: !widget.isSaving,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.shopFormLandmarkLabel,
                  hintText: l10n.shopFormLandmarkHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionCard(
            title: l10n.shopFormServiceAreasTitle,
            body: l10n.shopFormServiceAreasBody,
            children: [
              if (state.areas.isEmpty)
                Text(
                  l10n.shopFormServiceAreasEmpty,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final district in state.districts) ...[
                  if ((areasByDistrict[district.id] ?? const [])
                      .isNotEmpty) ...[
                    Text(
                      district.name,
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    for (final area in areasByDistrict[district.id]!)
                      CheckboxListTile(
                        key: ValueKey('shop-service-area-${area.id}'),
                        value:
                            state.isPrimaryArea(area.id) ||
                            state.isServiceAreaSelected(area.id),
                        onChanged:
                            widget.isSaving || state.isPrimaryArea(area.id)
                            ? null
                            : (_) => cubit.toggleServiceArea(area.id),
                        title: Text(area.name),
                        subtitle: state.isPrimaryArea(area.id)
                            ? Text(l10n.shopFormServiceAreasPrimaryBadge)
                            : null,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                  ],
                ],
              if (_showSelectionErrors && state.serviceAreaIds.isEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.shopFormServiceAreasRequired,
                  key: const ValueKey('shop-service-areas-error'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionCard(
            title: l10n.shopFormCategoriesTitle,
            body: l10n.shopFormCategoriesBody,
            children: [
              if (state.categories.isEmpty)
                Text(
                  l10n.shopFormCategoriesEmpty,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final category in state.categories)
                  CheckboxListTile(
                    key: ValueKey('shop-category-${category.id}'),
                    value: state.isCategorySelected(category.id),
                    onChanged: widget.isSaving
                        ? null
                        : (_) => cubit.toggleCategory(category.id),
                    title: Text(category.name),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
              if (_showSelectionErrors && state.repairCategoryIds.isEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.shopFormCategoriesRequired,
                  key: const ValueKey('shop-categories-error'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          if (widget.saveFailure != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              key: const ValueKey('shop-form-error'),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                shopFailureMessage(l10n, widget.saveFailure!),
                style: TextStyle(color: colorScheme.onErrorContainer),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            key: const ValueKey('shop-form-submit'),
            onPressed: widget.isSaving ? null : () => unawaited(_submit()),
            child: widget.isSaving
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(widget.savingLabel),
                    ],
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.body,
    required this.children,
  });

  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
