import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_provider.dart';
import '../widgets/brand_theme.dart';
import '../widgets/product_image.dart';

class DetailScreen extends StatefulWidget {
  final Product product;
  final String? heroTag;
  const DetailScreen({super.key, required this.product, this.heroTag});
  @override State<DetailScreen> createState() => _DetailScreenState();
}
class _DetailScreenState extends State<DetailScreen> {
  int _page = 0;
  String? _size;
  String _color = 'As pictured';
  bool get _hasColors => _sizes.isNotEmpty || widget.product.category == 'womens-bags';
  String get _variant => [
    if (_size != null) 'Size $_size',
    if (_hasColors) _color,
  ].join(' · ');
  List<String> get _sizes {
    final category = widget.product.category;
    if (category == 'womens-dresses' || category == 'tops' || category == 'mens-shirts') return ['XS', 'S', 'M', 'L', 'XL'];
    if (category == 'womens-shoes' || category == 'mens-shoes') return ['36', '37', '38', '39', '40', '41', '42', '43'];
    return [];
  }
  @override Widget build(BuildContext context) {
    final p = widget.product;
    final shop = context.watch<ShopProvider>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(appBar: AppBar(title: const Text('The details'), actions: [
      IconButton(tooltip: 'Copy deep link', icon: const Icon(Icons.link), onPressed: () async {
        await Clipboard.setData(ClipboardData(text: 'narxoz://store/product/${p.id}'));
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product link copied')));
      }),
      IconButton(tooltip: 'Favorite', icon: Icon(shop.isFavorite(p.id) ? Icons.favorite : Icons.favorite_border),
        onPressed: () => context.read<ShopProvider>().toggleFavorite(p))]),
      body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
        final height = (constraints.maxWidth * .85).clamp(200.0, 420.0).toDouble();
        return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
          Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Column(children: [
            ClipRRect(borderRadius: BorderRadius.circular(28), child: SizedBox(height: height, child: PageView.builder(
              itemCount: p.photos.length, onPageChanged: (i) => setState(() => _page = i), itemBuilder: (_, i) {
                final image = ProductImage(p.photos[i]);
                return i == 0 && widget.heroTag != null ? Hero(tag: widget.heroTag!, child: image) : image;
              }))),
            const SizedBox(height: 12), Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(p.photos.length, (i) => AnimatedContainer(duration: const Duration(milliseconds: 180), margin: const EdgeInsets.symmetric(horizontal: 3), height: 7, width: i == _page ? 22 : 7, decoration: BoxDecoration(color: i == _page ? colors.primary : colors.outlineVariant, borderRadius: BorderRadius.circular(9))))),
            const SizedBox(height: 24),
          ]))),
          Text(p.brand.toUpperCase(), style: TextStyle(color: colors.primary, letterSpacing: 2, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6), Text(p.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12), Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(money(p.salePrice), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Chip(avatar: const Icon(Icons.star_rounded, color: Color(0xFFB78B3D), size: 18), label: Text(p.rating.toStringAsFixed(1))),
            if (p.discount > 0) Chip(label: Text('${p.discount.round()}% off')),
          ]),
          const SizedBox(height: 12), Text(p.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 20), Wrap(spacing: 8, runSpacing: 6, children: [Chip(label: Text(categoryLabel(p.category))), Chip(label: Text(p.stock > 0 ? '${p.stock} available' : 'Sold out'))]),
          if (_sizes.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Select size', style: Theme.of(context).textTheme.titleMedium),
            const Text('Demo size options · not live inventory', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: _sizes.map((size) => ChoiceChip(
              label: Text(size), selected: _size == size, onSelected: (_) => setState(() => _size = size),
            )).toList()),
          ],
          if (_hasColors) ...[
            const SizedBox(height: 16),
            Text('Color preference', style: Theme.of(context).textTheme.titleMedium),
            const Text('Simulated options; product photos remain as shown.', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: ['As pictured', 'Black', 'Cream', 'Brown'].map((color) => ChoiceChip(
              label: Text(color), selected: _color == color, onSelected: (_) => setState(() => _color = color),
            )).toList()),
          ],
          const SizedBox(height: 20), const Divider(), const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.local_shipping_outlined), title: Text('Complimentary delivery over \$100'), subtitle: Text('Demo store · no real purchases')),
        ]);
      })),
      bottomNavigationBar: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 12), child: FilledButton.icon(
        onPressed: shop.quantity(p.id) >= p.stock || (_sizes.isNotEmpty && _size == null) ? null : () async {
          final added = await context.read<ShopProvider>().add(p, variant: _variant);
          if (context.mounted && added) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${p.title} added to your bag'), duration: const Duration(seconds: 2)));
        }, icon: const Icon(Icons.shopping_bag_outlined), label: Text(shop.quantity(p.id) >= p.stock ? 'Stock limit reached' : _sizes.isNotEmpty && _size == null ? 'Select a size' : 'Add to bag · ${money(p.salePrice)}')))),
    );
  }
}
