import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CatalogPhoto extends StatelessWidget {
  const CatalogPhoto({
    super.key,
    required this.remoteUrl,
    required this.assetPath,
    required this.placeholder,
  });

  final String remoteUrl;
  final String? assetPath;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    final fallback = path == null
        ? placeholder
        : Image.asset(path,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => placeholder);
    return remoteUrl.isEmpty
        ? fallback
        : CachedNetworkImage(
            imageUrl: remoteUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => fallback,
            errorWidget: (context, url, error) => fallback,
          );
  }
}
