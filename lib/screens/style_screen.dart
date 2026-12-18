import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_panel.dart';

class StyleScreen extends StatefulWidget {
  const StyleScreen({super.key});
  @override State<StyleScreen> createState() => _StyleScreenState();
}
class _StyleScreenState extends State<StyleScreen> {
  String _mood = 'Everyday';
  double _budget = 100;
  static const moods = {
    'Everyday': {'tops', 'mens-shirts', 'womens-bags', 'womens-shoes', 'mens-shoes'},
    'Evening': {'womens-dresses', 'womens-jewellery', 'womens-watches', 'mens-watches', 'fragrances'},
    'Accessories': {'womens-bags', 'sunglasses', 'womens-jewellery', 'womens-watches', 'mens-watches'},
  };
  @override Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final matches = catalog.all.where((p) => moods[_mood]!.contains(p.category) && p.salePrice <= _budget).toList()..sort((a,b) => b.rating.compareTo(a.rating));
    return Scaffold(appBar: AppBar(title: const Text('Style Match')), body: SafeArea(child: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Your mood. Your edit.', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8), const Text('Choose a mood and budget. We curate matching categories, ranked by customer rating.'), const SizedBox(height: 18),
        Wrap(spacing: 8, runSpacing: 8, children: moods.keys.map((m) => ChoiceChip(label: Text(m), selected: _mood == m, onSelected: (_) => setState(() => _mood = m))).toList()),
        const SizedBox(height: 16), Text('Budget: up to \$${_budget.round()}', style: Theme.of(context).textTheme.titleMedium), Slider(value: _budget, min: 10, max: 300, divisions: 29, label: '\$${_budget.round()}', onChanged: (v) => setState(() => _budget = v)),
        Text('${matches.length} matches', style: Theme.of(context).textTheme.titleLarge),
      ]))),
      if (catalog.status == FeedStatus.loading && !catalog.hasCache) const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
      else if (matches.isEmpty) SliverToBoxAdapter(child: StatePanel(icon: Icons.auto_awesome, title: 'No matches yet', message: catalog.hasCache ? 'Try increasing your budget or changing the mood.' : 'Load the catalog first.'))
      else ProductGrid(products: matches, scope: 'style'),
    ])));
  }
}
