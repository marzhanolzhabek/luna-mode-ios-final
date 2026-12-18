import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/detail_screen.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final String scope;
  const ProductGrid({super.key, required this.products, required this.scope});
  @override Widget build(BuildContext context) => SliverPadding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    sliver: SliverGrid(gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 270.0 + (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(0, 100).toDouble() * 5, mainAxisExtent: 305.0 + (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(0, 100).toDouble() * 6, crossAxisSpacing: 14, mainAxisSpacing: 16),
      delegate: SliverChildBuilderDelegate((context, index) {
        final p = products[index]; final tag = '$scope-${p.id}';
        return ProductCard(product: p, heroTag: tag, onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DetailScreen(product: p, heroTag: tag))));
      }, childCount: products.length)));
}
