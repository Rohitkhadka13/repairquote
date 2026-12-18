import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/authenticated_image.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/request_models.dart';
import '../../domain/request_repository.dart';

/// Loads a private request image over the authenticated API.
class AuthenticatedRequestImage extends StatelessWidget {
  const AuthenticatedRequestImage({
    super.key,
    required this.repository,
    required this.image,
    this.fit = BoxFit.cover,
  });

  final RequestRepository repository;
  final RepairRequestImage image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthenticatedPrivateImage(
      url: image.url,
      loadImage: repository.loadImage,
      fit: fit,
      semanticLabel: l10n.requestDetailPhotosTitle,
    );
  }
}
