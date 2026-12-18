import '../widgets/contact_footer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/brand_theme.dart';
import '../widgets/hero_banner.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_panel.dart';
import 'style_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final _catalogKey = GlobalKey();
  int _visibleLimit = 24;
  void _explore() {
    final target = _catalogKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    }
  }
  @override Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(onRefresh: () => context.read<CatalogProvider>().load(), child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(), slivers: [
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        HeroBanner(onExplore: _explore, onSecondary: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StyleScreen()))),
        const SizedBox(height: 20),
        if (catalog.status == FeedStatus.error)
          Card(child: ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(catalog.hasCache ? 'Offline • saved collection' : 'Connection lost'),
            subtitle: Text(catalog.hasCache ? 'Photos may need internet.' : 'Check your connection.'),
            trailing: TextButton(onPressed: () => context.read<CatalogProvider>().load(), child: const Text('Retry')),
          )),
        const SizedBox(height: 10),
        Row(key: _catalogKey, children: [
          Expanded(child: Text('The collection', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700, letterSpacing: -.8))),
          IconButton(tooltip: 'Refresh collection', onPressed: () => context.read<CatalogProvider>().load(),
            icon: const Icon(Icons.refresh_rounded)),
        ]),
        const SizedBox(height: 12),
        TextField(onChanged: (value) { setState(() => _visibleLimit = 24); context.read<CatalogProvider>().setQuery(value); },
          decoration: const InputDecoration(hintText: 'Search styles, brands or categories', prefixIcon: Icon(Icons.search))),
        const SizedBox(height: 12), SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: catalog.categories.map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(categoryLabel(c)), selected: catalog.category == c, onSelected: (_) { setState(() => _visibleLimit = 24); context.read<CatalogProvider>().setCategory(c); }))).toList())),
        const SizedBox(height: 12), Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${catalog.visible.length} pieces', style: TextStyle(color: colors.onSurfaceVariant))])),
          PopupMenuButton<ProductSort>(tooltip: 'Sort products', initialValue: catalog.sort, onSelected: context.read<CatalogProvider>().setSort, itemBuilder: (_) => const [PopupMenuItem(value: ProductSort.curated, child: Text('Curated')), PopupMenuItem(value: ProductSort.lowPrice, child: Text('Price: low to high')), PopupMenuItem(value: ProductSort.highPrice, child: Text('Price: high to low')), PopupMenuItem(value: ProductSort.rating, child: Text('Top rated'))], child: const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.tune))),
        ]),
      ]))),
      if (catalog.status == FeedStatus.loading && !catalog.hasCache) const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(50), child: Center(child: CircularProgressIndicator())))
      else ...[
        if (catalog.status == FeedStatus.loading) const SliverToBoxAdapter(child: LinearProgressIndicator()),
        if (catalog.visible.isNotEmpty) ProductGrid(products: catalog.visible.take(_visibleLimit).toList(), scope: 'home')
        else if (catalog.status == FeedStatus.success || catalog.hasCache) const SliverToBoxAdapter(child: StatePanel(icon: Icons.search_off, title: 'No matches', message: 'Try another keyword or category.')),
      ],
      if (catalog.visible.length > _visibleLimit)
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(16), child: Center(
          child: OutlinedButton.icon(onPressed: () => setState(() => _visibleLimit += 24),
            icon: const Icon(Icons.expand_more), label: Text('Load more ($_visibleLimit of ${catalog.visible.length})'))))),
      const SliverToBoxAdapter(child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24), child: ContactFooter())),
    ]));
  }
}
