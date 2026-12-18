import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/catalog_repository.dart';
import '../../domain/shop_models.dart';
import '../bloc/shop_cubit.dart';
import '../bloc/shop_form_cubit.dart';
import '../bloc/shop_state.dart';
import '../shop_failure_messages.dart';
import '../widgets/business_form_view.dart';

/// Edits the owner's shop profile. Closed shops cannot be edited.
class ShopEditPage extends StatefulWidget {
  const ShopEditPage({super.key, required this.catalogRepository});

  final CatalogRepository catalogRepository;

  @override
  State<ShopEditPage> createState() => _ShopEditPageState();
}

class _ShopEditPageState extends State<ShopEditPage> {
  late final ShopFormCubit _formCubit = ShopFormCubit(
    repository: widget.catalogRepository,
  );
  String? _loadedBusinessId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final shop = context.read<ShopCubit>();
      if (shop.state.status == ShopLoadStatus.initial) {
        unawaited(shop.load());
      }
      _maybeLoadForm();
    });
  }

  @override
  void dispose() {
    unawaited(_formCubit.close());
    super.dispose();
  }

  void _maybeLoadForm() {
    if (!mounted) {
      return;
    }
    final shopState = context.read<ShopCubit>().state;
    final business = shopState.business;
    if (business == null || business.status == BusinessStatus.closed) {
      return;
    }
    if (_loadedBusinessId == business.id) {
      return;
    }
    _loadedBusinessId = business.id;
    unawaited(_formCubit.load(existing: business));
  }

  Future<bool> _save({
    required ShopBusinessInput input,
    required List<String> serviceAreaIds,
    required List<String> repairCategoryIds,
  }) async {
    final saved = await context.read<ShopCubit>().updateBusiness(
      input: input,
      serviceAreaIds: serviceAreaIds,
      repairCategoryIds: repairCategoryIds,
    );
    if (saved && mounted) {
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(RoutePaths.shop);
      }
    }
    return saved;
  }

  void _backToShop() {
    context.go(RoutePaths.shop);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopEditTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: BlocConsumer<ShopCubit, ShopState>(
              listener: (context, state) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _maybeLoadForm();
                });
              },
              builder: (context, state) {
                final business = state.business;
                if (business == null) {
                  if (state.status == ShopLoadStatus.failure) {
                    return _EditMessage(
                      icon: Icons.cloud_off_outlined,
                      title: l10n.shopLoadFailedTitle,
                      body: state.failure == null
                          ? l10n.shopUnknownError
                          : shopFailureMessage(l10n, state.failure!),
                      buttonLabel: l10n.shopRetry,
                      buttonKey: const ValueKey('shop-edit-retry'),
                      onPressed: () =>
                          unawaited(context.read<ShopCubit>().load()),
                    );
                  }
                  if (state.status == ShopLoadStatus.ready) {
                    return _EditMessage(
                      icon: Icons.storefront_outlined,
                      title: l10n.shopEditUnavailableTitle,
                      body: l10n.shopEditUnavailableBody,
                      buttonLabel: l10n.shopInboxBackToShop,
                      buttonKey: const ValueKey('shop-edit-back'),
                      onPressed: _backToShop,
                    );
                  }
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: AppSpacing.lg),
                        Text(l10n.shopLoading),
                      ],
                    ),
                  );
                }

                if (business.status == BusinessStatus.closed) {
                  return _EditMessage(
                    icon: Icons.block,
                    title: l10n.shopClosedTitle,
                    body: l10n.shopClosedBody,
                    buttonLabel: l10n.shopInboxBackToShop,
                    buttonKey: const ValueKey('shop-edit-back'),
                    onPressed: _backToShop,
                  );
                }

                return BlocProvider<ShopFormCubit>.value(
                  value: _formCubit,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    child: BusinessFormView(
                      existing: business,
                      isSaving: state.isSaving,
                      saveFailure: state.failure,
                      submitLabel: l10n.shopFormSave,
                      savingLabel: l10n.shopFormSaving,
                      onSubmit: _save,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EditMessage extends StatelessWidget {
  const _EditMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.buttonKey,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final String buttonLabel;
  final Key buttonKey;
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
