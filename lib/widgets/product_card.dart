import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_provider.dart';
import 'brand_theme.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final String heroTag;
  final VoidCallback onTap;
  const ProductCard({super.key, required this.product, required this.heroTag, required this.onTap});
  @override Widget build(BuildContext context) {
    final favorite = context.watch<ShopProvider>().isFavorite(product.id);
    final colors = Theme.of(context).colorScheme;
    return Material(color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outlineVariant.withAlpha(130))), clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Stack(fit: StackFit.expand, children: [Hero(tag: heroTag, child: ProductImage(product.thumbnail)),
          Positioned(top: 5, right: 5, child: IconButton.filledTonal(tooltip: favorite ? 'Remove favorite' : 'Save favorite',
            onPressed: () => context.read<ShopProvider>().toggleFavorite(product), icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, size: 20))),
          if (product.discount >= 10) Positioned(left: 8, bottom: 8, child: DecoratedBox(decoration: BoxDecoration(color: wine, borderRadius: BorderRadius.circular(10)),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), child: Text('${product.discount.round()}% OFF', style: const TextStyle(color: Colors.white, fontSize: 10))))),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.brand.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, letterSpacing: 1, color: colors.primary)),
          Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 5), Row(children: [Expanded(child: Text(money(product.salePrice), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: colors.primary))),
            const Icon(Icons.star_rounded, size: 14, color: Color(0xFFB78B3D)), Text(product.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 11))]),
        ])),
      ])));
  }
}
