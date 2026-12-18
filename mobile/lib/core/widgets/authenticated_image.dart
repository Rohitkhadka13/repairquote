import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Loads a private image over the authenticated API.
///
/// Images are never fetched from an unauthenticated URL, so the widget owns
/// the loading and failure states instead of using [Image.network].
class AuthenticatedPrivateImage extends StatefulWidget {
  const AuthenticatedPrivateImage({
    super.key,
    required this.url,
    required this.loadImage,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String url;
  final Future<Uint8List> Function(String url) loadImage;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  State<AuthenticatedPrivateImage> createState() =>
      _AuthenticatedPrivateImageState();
}

class _AuthenticatedPrivateImageState extends State<AuthenticatedPrivateImage> {
  late Future<Uint8List> _bytes = _load();

  Future<Uint8List> _load() => widget.loadImage(widget.url);

  @override
  void didUpdateWidget(covariant AuthenticatedPrivateImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _bytes = _load();
    }
  }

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
          semanticLabel: widget.semanticLabel,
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
