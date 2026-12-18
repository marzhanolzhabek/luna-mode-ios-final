import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const ProductImage(this.url, {super.key, this.fit = BoxFit.contain});
  @override Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ColoredBox(color: bg, child: url.isEmpty ? const Center(child: Icon(Icons.image_not_supported_outlined)) : Image.network(url,
      width: double.infinity, height: double.infinity, fit: fit,
      loadingBuilder: (context, child, progress) => progress == null ? child : const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported_outlined, size: 32)),
    ));
  }
}
