import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_panel.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override Widget build(BuildContext context) {
    final products = context.watch<ShopProvider>().favorites;
    if (products.isEmpty) return const StatePanel(icon: Icons.favorite_border, title: 'Your wish list awaits', message: 'Tap a heart to save a piece for later.');
    return CustomScrollView(slivers: [SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(16), child: Text('${products.length} saved pieces · Your personal edit', style: Theme.of(context).textTheme.titleMedium))), ProductGrid(products: products, scope: 'favorites')]);
  }
}
