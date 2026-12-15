import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/request_models.dart';
import '../../domain/request_repository.dart';

/// Loads a private request image over the authenticated API.
///
/// Images are never fetched from an unauthenticated URL, so the widget owns
/// the loading and failure states instead of using [Image.network].
class AuthenticatedRequestImage extends StatefulWidget {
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
  State<AuthenticatedRequestImage> createState() =>
      _AuthenticatedRequestImageState();
}

class _AuthenticatedRequestImageState extends State<AuthenticatedRequestImage> {
  late Future<Uint8List> _bytes = _load();

  Future<Uint8List> _load() => widget.repository.loadImage(widget.image.url);

  void _retry() {
    setState(() {
      _bytes = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: InkWell(
              onTap: _retry,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.requestRetry,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return Image.memory(
          snapshot.data!,
          fit: widget.fit,
          gaplessPlayback: true,
          semanticLabel: l10n.requestDetailPhotosTitle,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: Icon(
              Icons.broken_image_outlined,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
