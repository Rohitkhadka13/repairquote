import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../../catalog/presentation/bloc/catalog_cubit.dart';
import '../../../catalog/presentation/bloc/catalog_state.dart';
import '../../../catalog/presentation/catalog_failure_messages.dart';
import '../../../catalog/presentation/widgets/catalog_picker_sheets.dart';
import '../../../catalog/presentation/widgets/catalog_selector_tile.dart';
import '../../domain/request_failure.dart';
import '../../domain/request_models.dart';
import '../../domain/request_repository.dart';
import '../bloc/request_wizard_cubit.dart';
import '../bloc/request_wizard_state.dart';
import '../bloc/requests_cubit.dart';
import '../request_failure_messages.dart';
import '../widgets/authenticated_request_image.dart';

class RequestWizardPage extends StatefulWidget {
  const RequestWizardPage({super.key, required this.repository, this.draftId});

  final RequestRepository repository;
  final String? draftId;

  @override
  State<RequestWizardPage> createState() => _RequestWizardPageState();
}

class _RequestWizardPageState extends State<RequestWizardPage> {
  late final RequestsCubit _requestsCubit = context.read<RequestsCubit>();
  String? _hydratedDraftId;
  bool _navigatedAfterSubmit = false;
  bool _navigatedAfterCancel = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      context.read<RequestWizardCubit>().start(draftId: widget.draftId),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _hydrateFromState(context.read<RequestWizardCubit>().state);
    });
  }

  void _hydrateFromState(RequestWizardState state) {
    final draft = state.hydratedDraft;
    if (draft == null || _hydratedDraftId == draft.id) {
      return;
    }
    _hydratedDraftId = draft.id;
    final area = draft.area;
    unawaited(
      context.read<CatalogCubit>().hydrateSelection(
        deviceModel: draft.deviceModel,
        customDeviceLabel: draft.customDeviceLabel,
        repairCategory: draft.repairCategory,
        district: area == null
            ? null
            : District(id: area.districtId, name: area.districtName),
        area: area == null
            ? null
            : Area(id: area.id, districtId: area.districtId, name: area.name),
      ),
    );
  }

  Future<void> _leave() async {
    unawaited(_requestsCubit.refresh());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.home);
    }
  }

  Future<void> _handleBack() async {
    final wizard = context.read<RequestWizardCubit>();
    if (wizard.state.step != RequestWizardStep.device) {
      wizard.previousStep();
      return;
    }
    await _leave();
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.wizardDiscardDraftTitle),
        content: Text(l10n.wizardDiscardDraftBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.requestDetailKeep),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.wizardDiscardDraftConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<RequestWizardCubit>().cancelDraft();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<RequestWizardCubit, RequestWizardState>(
      listenWhen: (previous, current) =>
          current.hydratedDraft?.id != previous.hydratedDraft?.id ||
          (current.submitted && !previous.submitted) ||
          (current.cancelled && !previous.cancelled),
      listener: (context, state) {
        if (state.hydratedDraft != null) {
          _hydrateFromState(state);
        }
        final draft = state.draft;
        if (state.submitted && draft != null && !_navigatedAfterSubmit) {
          _navigatedAfterSubmit = true;
          unawaited(_requestsCubit.refresh());
          context.go(RoutePaths.requestDetail.replaceFirst(':id', draft.id));
        }
        if (state.cancelled && !_navigatedAfterCancel) {
          _navigatedAfterCancel = true;
          unawaited(_requestsCubit.refresh());
          context.go(RoutePaths.home);
        }
      },
      child: BlocBuilder<RequestWizardCubit, RequestWizardState>(
        builder: (context, state) {
          return PopScope(
            canPop: state.step == RequestWizardStep.device,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                unawaited(_requestsCubit.refresh());
                return;
              }
              context.read<RequestWizardCubit>().previousStep();
            },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => unawaited(_handleBack()),
                  icon: const Icon(Icons.arrow_back),
                ),
                title: Text(
                  state.draft == null ? l10n.wizardTitle : l10n.wizardEditTitle,
                ),
                actions: [
                  if (state.draft != null &&
                      state.draft!.status == RepairRequestStatus.draft)
                    PopupMenuButton<String>(
                      key: const ValueKey('wizard-menu'),
                      tooltip: l10n.wizardDiscardDraft,
                      onSelected: (value) {
                        if (value == 'discard') {
                          unawaited(_confirmDiscard());
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'discard',
                          child: Text(l10n.wizardDiscardDraft),
                        ),
                      ],
                    ),
                ],
              ),
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _body(context, l10n, state),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    RequestWizardState state,
  ) {
    if (state.isLoadingDraft) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.catalogLoading),
          ],
        ),
      );
    }

    if (state.loadFailure != null) {
      return _DraftLoadError(
        message: state.loadFailure is RequestConflictFailure
            ? l10n.wizardDraftLoadConflict
            : requestFailureMessage(l10n, state.loadFailure!),
        onRetry: () =>
            context.read<RequestWizardCubit>().start(draftId: widget.draftId),
        onOpen:
            state.loadFailure is RequestConflictFailure &&
                widget.draftId != null
            ? () => context.go(
                RoutePaths.requestDetail.replaceFirst(':id', widget.draftId!),
              )
            : null,
      );
    }

    return Column(
      children: [
        _ProgressHeader(state: state),
        if (state.failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: _FailureBanner(
              message: requestFailureMessage(l10n, state.failure!),
            ),
          ),
        Expanded(
          child: IndexedStack(
            index: state.step.index,
            children: [
              _DeviceStep(repository: widget.repository),
              _ProblemStep(repository: widget.repository),
              const _AreaStep(),
              _ReviewStep(repository: widget.repository),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.state});

  final RequestWizardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.wizardStepProgress(
                    current: state.stepNumber,
                    total: state.totalSteps,
                  ),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              if (state.isSaving) ...[
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.wizardSaving,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: state.stepNumber / state.totalSteps,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceStep extends StatefulWidget {
  const _DeviceStep({required this.repository});

  final RequestRepository repository;

  @override
  State<_DeviceStep> createState() => _DeviceStepState();
}

class _DeviceStepState extends State<_DeviceStep> {
  String? _validationError;

  Future<void> _pickBrand(CatalogCubit cubit, CatalogState state) async {
    final brand = await showBrandPickerSheet(
      context: context,
      brands: state.brands,
      selected: state.selectedBrand,
    );
    if (brand != null) {
      await cubit.selectBrand(brand);
    }
  }

  Future<void> _pickModel(CatalogCubit cubit) async {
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

  Future<void> _continue(CatalogState catalog) async {
    final l10n = AppLocalizations.of(context);
    if (!catalog.hasDevice) {
      setState(() => _validationError = l10n.wizardDeviceValidation);
      return;
    }
    setState(() => _validationError = null);
    final wizard = context.read<RequestWizardCubit>();
    final model = catalog.selectedModel;
    await wizard.saveDevice(
      deviceModelId: model?.id,
      customDeviceLabel: catalog.isCustomDevice
          ? catalog.customDeviceLabel.trim()
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wizardState = context.watch<RequestWizardCubit>().state;
    final cubit = context.read<CatalogCubit>();

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, catalog) {
        if (catalog.loadStatus == CatalogLoadStatus.initial ||
            catalog.loadStatus == CatalogLoadStatus.loading) {
          return _CenteredMessage(
            message: l10n.catalogLoading,
            child: const CircularProgressIndicator(),
          );
        }
        if (catalog.loadStatus == CatalogLoadStatus.failure) {
          return _CenteredMessage(
            message: catalog.loadFailure == null
                ? l10n.catalogUnknownError
                : catalogFailureMessage(l10n, catalog.loadFailure!),
            child: FilledButton(
              key: const ValueKey('wizard-catalog-retry'),
              onPressed: cubit.load,
              child: Text(l10n.requestRetry),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            _StepHeader(
              title: l10n.wizardDeviceTitle,
              body: l10n.wizardDeviceBody,
            ),
            const SizedBox(height: AppSpacing.xl),
            CatalogSelectorTile(
              key: const ValueKey('wizard-brand-tile'),
              label: l10n.catalogBrandLabel,
              hint: l10n.catalogBrandHint,
              icon: Icons.sell_outlined,
              value: catalog.selectedBrand?.name,
              onTap: () => _pickBrand(cubit, catalog),
            ),
            const SizedBox(height: AppSpacing.sm),
            CatalogSelectorTile(
              key: const ValueKey('wizard-model-tile'),
              label: l10n.catalogModelLabel,
              hint: catalog.selectedBrand == null
                  ? l10n.catalogModelHint
                  : l10n.catalogModelChoose,
              icon: Icons.devices_other_outlined,
              value: _modelValue(l10n, catalog),
              isLoading:
                  catalog.modelStatus == CatalogSectionStatus.loading &&
                  catalog.selectedModel == null,
              onTap: catalog.selectedBrand == null
                  ? null
                  : () => _pickModel(cubit),
            ),
            if (catalog.isCustomDevice) ...[
              const SizedBox(height: AppSpacing.md),
              _CustomDeviceField(
                key: const ValueKey('wizard-custom-device-field'),
                initialValue: catalog.customDeviceLabel,
                label: l10n.catalogCustomDeviceLabel,
                hint: l10n.catalogCustomDeviceHint,
                helper: l10n.catalogCustomDeviceHelper,
                onChanged: cubit.updateCustomDeviceLabel,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('wizard-use-listed-device'),
                  onPressed: cubit.useListedDevice,
                  child: Text(l10n.catalogUseListedDevice),
                ),
              ),
            ],
            if (_validationError != null) ...[
              const SizedBox(height: AppSpacing.md),
              _ValidationText(message: _validationError!),
            ],
            const SizedBox(height: AppSpacing.xl),
            _PrimaryAction(
              key: const ValueKey('wizard-device-continue'),
              label: l10n.wizardContinue,
              busyLabel: l10n.wizardSaving,
              isBusy: wizardState.isSaving,
              onPressed: wizardState.isSaving
                  ? null
                  : () => unawaited(_continue(catalog)),
            ),
          ],
        );
      },
    );
  }

  String? _modelValue(AppLocalizations l10n, CatalogState state) {
    if (state.isCustomDevice) {
      return state.customDeviceLabel.trim().isEmpty
          ? l10n.catalogUnlistedDevice
          : state.customDeviceLabel.trim();
    }
    return state.selectedModel == null
        ? null
        : '${state.selectedModel!.brandName} ${state.selectedModel!.name}';
  }
}

class _ProblemStep extends StatefulWidget {
  const _ProblemStep({required this.repository});

  final RequestRepository repository;

  @override
  State<_ProblemStep> createState() => _ProblemStepState();
}

class _ProblemStepState extends State<_ProblemStep> {
  final TextEditingController _description = TextEditingController();
  String? _validationError;
  bool _initializedFromDraft = false;

  @override
  void initState() {
    super.initState();
    final draft = context.read<RequestWizardCubit>().state.draft;
    if (draft?.description?.isNotEmpty == true) {
      _description.text = draft!.description!;
      _initializedFromDraft = true;
    }
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  void _syncFromDraft(RequestWizardState state) {
    if (_initializedFromDraft) {
      return;
    }
    final description = state.draft?.description;
    if (description != null && description.isNotEmpty) {
      _description.text = description;
      _initializedFromDraft = true;
    }
  }

  Future<void> _continue(CatalogState catalog) async {
    final l10n = AppLocalizations.of(context);
    final category = catalog.selectedCategory;
    final description = _description.text.trim();
    if (category == null || description.isEmpty) {
      setState(() => _validationError = l10n.wizardProblemValidation);
      return;
    }
    setState(() => _validationError = null);
    await context.read<RequestWizardCubit>().saveProblem(
      repairCategoryId: category.id,
      description: description,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wizardCubit = context.read<RequestWizardCubit>();

    return BlocConsumer<RequestWizardCubit, RequestWizardState>(
      listener: (context, state) => _syncFromDraft(state),
      builder: (context, state) {
        final draft = state.draft;
        if (draft == null) {
          return const SizedBox.shrink();
        }
        final catalog = context.watch<CatalogCubit>().state;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            _StepHeader(
              title: l10n.wizardProblemTitle,
              body: l10n.wizardProblemBody,
            ),
            const SizedBox(height: AppSpacing.xl),
            if (catalog.repairCategories.isEmpty)
              Text(l10n.catalogNoCategories)
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final category in catalog.repairCategories)
                    ChoiceChip(
                      key: ValueKey('wizard-category-${category.slug}'),
                      label: Text(category.name),
                      selected: catalog.selectedCategory == category,
                      onSelected: (_) =>
                          context.read<CatalogCubit>().selectCategory(category),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              key: const ValueKey('wizard-description'),
              controller: _description,
              enabled: !state.isSaving,
              maxLines: 7,
              minLines: 4,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(2000)],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.wizardDescriptionLabel,
                hintText: l10n.wizardDescriptionHint,
                helperText: l10n.wizardDescriptionHelper(
                  count: _description.text.runes.length,
                ),
                helperMaxLines: 3,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
            ),
            if (_validationError != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _ValidationText(message: _validationError!),
            ],
            const SizedBox(height: AppSpacing.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    l10n.wizardPhotoTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.wizardPhotoSlotCount(count: state.photoCount),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.wizardPhotoBody,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _WizardPhotoGrid(
              repository: widget.repository,
              state: state,
              editable: true,
            ),
            if (state.pendingPhotos.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              for (final photo in state.pendingPhotos)
                if (photo.status == PendingPhotoStatus.failed)
                  _FailedPhotoRow(
                    photo: photo,
                    onRetry: () => wizardCubit.retryPhoto(photo.localId),
                    onRemove: () =>
                        wizardCubit.removePendingPhoto(photo.localId),
                  ),
            ],
            const SizedBox(height: AppSpacing.xl),
            _PrimaryAction(
              key: const ValueKey('wizard-problem-continue'),
              label: l10n.wizardContinue,
              busyLabel: l10n.wizardSaving,
              isBusy: state.isSaving,
              onPressed: state.isSaving
                  ? null
                  : () => unawaited(_continue(catalog)),
            ),
          ],
        );
      },
    );
  }
}

class _AreaStep extends StatefulWidget {
  const _AreaStep();

  @override
  State<_AreaStep> createState() => _AreaStepState();
}

class _AreaStepState extends State<_AreaStep> {
  String? _validationError;

  Future<void> _pickDistrict(CatalogCubit cubit, CatalogState state) async {
    final district = await showDistrictPickerSheet(
      context: context,
      districts: state.districts,
      selected: state.selectedDistrict,
    );
    if (district != null) {
      await cubit.selectDistrict(district);
    }
  }

  Future<void> _pickArea(CatalogCubit cubit, CatalogState state) async {
    final area = await showAreaPickerSheet(
      context: context,
      areas: state.areas,
      selected: state.selectedArea,
    );
    if (area != null) {
      cubit.selectArea(area);
    }
  }

  Future<void> _continue(CatalogState catalog) async {
    final l10n = AppLocalizations.of(context);
    final area = catalog.selectedArea;
    if (area == null) {
      setState(() => _validationError = l10n.wizardAreaValidation);
      return;
    }
    setState(() => _validationError = null);
    await context.read<RequestWizardCubit>().saveArea(areaId: area.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wizardState = context.watch<RequestWizardCubit>().state;
    final cubit = context.read<CatalogCubit>();

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, catalog) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            _StepHeader(title: l10n.wizardAreaTitle, body: l10n.wizardAreaBody),
            const SizedBox(height: AppSpacing.xl),
            CatalogSelectorTile(
              key: const ValueKey('wizard-district-tile'),
              label: l10n.catalogDistrictLabel,
              hint: l10n.catalogDistrictHint,
              icon: Icons.map_outlined,
              value: catalog.selectedDistrict?.name,
              onTap: () => _pickDistrict(cubit, catalog),
            ),
            const SizedBox(height: AppSpacing.sm),
            CatalogSelectorTile(
              key: const ValueKey('wizard-area-tile'),
              label: l10n.catalogAreaLabel,
              hint: catalog.selectedDistrict == null
                  ? l10n.catalogAreaHint
                  : l10n.catalogAreaChoose,
              icon: Icons.location_on_outlined,
              value: catalog.selectedArea?.name,
              isLoading:
                  catalog.areaStatus == CatalogSectionStatus.loading &&
                  catalog.selectedArea == null,
              onTap:
                  catalog.selectedDistrict == null ||
                      catalog.areaStatus == CatalogSectionStatus.loading
                  ? null
                  : () => _pickArea(cubit, catalog),
            ),
            if (catalog.areaStatus == CatalogSectionStatus.failure) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      catalog.areaFailure == null
                          ? l10n.catalogAreaLoadError
                          : catalogFailureMessage(l10n, catalog.areaFailure!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: cubit.retryAreas,
                    child: Text(l10n.requestRetry),
                  ),
                ],
              ),
            ],
            if (catalog.areaStatus == CatalogSectionStatus.empty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.catalogNoAreas),
            ],
            if (_validationError != null) ...[
              const SizedBox(height: AppSpacing.md),
              _ValidationText(message: _validationError!),
            ],
            const SizedBox(height: AppSpacing.xl),
            _PrimaryAction(
              key: const ValueKey('wizard-area-continue'),
              label: l10n.wizardContinue,
              busyLabel: l10n.wizardSaving,
              isBusy: wizardState.isSaving,
              onPressed: wizardState.isSaving
                  ? null
                  : () => unawaited(_continue(catalog)),
            ),
          ],
        );
      },
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.repository});

  final RequestRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<RequestWizardCubit>().state;
    final draft = state.draft;
    if (draft == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        _StepHeader(title: l10n.wizardReviewTitle, body: l10n.wizardReviewBody),
        const SizedBox(height: AppSpacing.lg),
        _ReviewSection(
          title: l10n.wizardReviewDevice,
          value: draft.deviceLabel,
          onEdit: () => context.read<RequestWizardCubit>().goToStep(
            RequestWizardStep.device,
          ),
        ),
        _ReviewSection(
          title: l10n.wizardReviewProblem,
          value: draft.problemLabel,
          onEdit: () => context.read<RequestWizardCubit>().goToStep(
            RequestWizardStep.problem,
          ),
        ),
        _ReviewSection(
          title: l10n.wizardReviewDescription,
          value: draft.description ?? '',
          onEdit: () => context.read<RequestWizardCubit>().goToStep(
            RequestWizardStep.problem,
          ),
        ),
        _ReviewSection(
          title: l10n.wizardReviewArea,
          value: draft.areaLabel,
          onEdit: () => context.read<RequestWizardCubit>().goToStep(
            RequestWizardStep.area,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                l10n.wizardReviewPhotos,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.requestsPhotoCount(count: state.photoCount),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.photoCount == 0)
          Text(
            l10n.wizardReviewNoPhotos,
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          _WizardPhotoGrid(
            repository: repository,
            state: state,
            editable: false,
          ),
        if (state.pendingPhotos.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          _ValidationText(message: l10n.wizardPhotoPendingBlock),
        ],
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.disclaimerTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.disclaimerBody,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.wizardReviewNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _PrimaryAction(
          key: const ValueKey('wizard-submit'),
          label: l10n.wizardSubmitCta,
          busyLabel: l10n.wizardSubmitting,
          isBusy: state.isSubmitting,
          onPressed: state.canSubmit
              ? () => unawaited(context.read<RequestWizardCubit>().submit())
              : null,
        ),
      ],
    );
  }
}

class _WizardPhotoGrid extends StatelessWidget {
  const _WizardPhotoGrid({
    required this.repository,
    required this.state,
    required this.editable,
  });

  final RequestRepository repository;
  final RequestWizardState state;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final draft = state.draft;
    if (draft == null) {
      return const SizedBox.shrink();
    }
    final children = <Widget>[
      for (final image in draft.images)
        _UploadedPhotoTile(
          key: ValueKey('wizard-image-${image.id}'),
          repository: repository,
          image: image,
          isDeleting: state.deletingImageIds.contains(image.id),
          onDelete: editable && !state.isBusy
              ? () => context.read<RequestWizardCubit>().deletePhoto(image.id)
              : null,
        ),
      for (final photo in state.pendingPhotos)
        _PendingPhotoTile(
          key: ValueKey('wizard-pending-${photo.localId}'),
          photo: photo,
        ),
      if (editable && state.canAddPhoto)
        _AddPhotoTile(
          key: const ValueKey('wizard-add-photo'),
          onTap: () => context.read<RequestWizardCubit>().pickAndUploadPhoto(),
        ),
    ];

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      children: children,
    );
  }
}

class _UploadedPhotoTile extends StatelessWidget {
  const _UploadedPhotoTile({
    super.key,
    required this.repository,
    required this.image,
    required this.isDeleting,
    required this.onDelete,
  });

  final RequestRepository repository;
  final RepairRequestImage image;
  final bool isDeleting;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AuthenticatedRequestImage(repository: repository, image: image),
          if (onDelete != null)
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: IconButton(
                  key: ValueKey('wizard-delete-image-${image.id}'),
                  tooltip: l10n.wizardPhotoDeleteTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: isDeleting ? null : onDelete,
                  icon: isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.close, size: 18, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingPhotoTile extends StatelessWidget {
  const _PendingPhotoTile({super.key, required this.photo});

  final PendingPhoto photo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUploading = photo.status == PendingPhotoStatus.uploading;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(photo.bytes, fit: BoxFit.cover),
          Container(
            color: Colors.black45,
            alignment: Alignment.center,
            child: isUploading
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: photo.progress <= 0 ? null : photo.progress,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        photo.progress <= 0
                            ? l10n.wizardPhotoUploading
                            : '${(photo.progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  )
                : const Icon(
                    Icons.error_outline,
                    color: Colors.white,
                    size: 28,
                  ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: colorScheme.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.wizardAddPhoto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _FailedPhotoRow extends StatelessWidget {
  const _FailedPhotoRow({
    required this.photo,
    required this.onRetry,
    required this.onRemove,
  });

  final PendingPhoto photo;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.wizardPhotoUploadFailed,
            style: TextStyle(color: colorScheme.onErrorContainer),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              TextButton(
                onPressed: onRetry,
                child: Text(l10n.wizardPhotoRetry),
              ),
              TextButton(
                onPressed: onRemove,
                child: Text(l10n.wizardPhotoRemove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({
    required this.title,
    required this.value,
    required this.onEdit,
  });

  final String title;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.trim().isEmpty ? '—' : value,
                    style: textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onEdit, child: Text(l10n.wizardEdit)),
          ],
        ),
      ),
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
        helperMaxLines: 3,
        counterText: '',
      ),
      onChanged: widget.onChanged,
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          body,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final String busyLabel;
  final bool isBusy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(busyLabel),
              ],
            )
          : Text(label),
    );
  }
}

class _ValidationText extends StatelessWidget {
  const _ValidationText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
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
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            const SizedBox(height: AppSpacing.lg),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DraftLoadError extends StatelessWidget {
  const _DraftLoadError({
    required this.message,
    required this.onRetry,
    this.onOpen,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onOpen;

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
              Icons.error_outline,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.wizardDraftLoadFailedTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: onRetry, child: Text(l10n.requestRetry)),
            if (onOpen != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onOpen, child: Text(l10n.homeViewRequest)),
            ],
          ],
        ),
      ),
    );
  }
}
