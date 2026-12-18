import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import '../widgets/brand_theme.dart';
import '../widgets/product_image.dart';
import '../widgets/state_panel.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    if (shop.cart.isEmpty) return const StatePanel(icon: Icons.shopping_bag_outlined, title: 'Your bag is empty', message: 'Discover something you love and add it to your bag.');
    return ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(shop.subtotal >= 100 ? '✦ Free delivery unlocked!' : '${money(100 - shop.subtotal)} until free delivery'), const SizedBox(height: 10), ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: (shop.subtotal / 100).clamp(0.0, 1.0).toDouble(), minHeight: 7)),
      ]))),
      const SizedBox(height: 12), ...shop.cart.map((item) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(width: 68, height: 90, child: ProductImage(item.product.thumbnail))), const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.product.title, style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 5), if (item.variant.isNotEmpty) Text(item.variant, style: Theme.of(context).textTheme.bodySmall), Text(money(item.total)), Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          IconButton(tooltip: 'Decrease quantity', onPressed: () => context.read<ShopProvider>().decrease(item.product, variant: item.variant), icon: const Icon(Icons.remove_circle_outline)), Text('${item.quantity}'), IconButton(tooltip: 'Increase quantity', onPressed: shop.quantity(item.product.id) >= item.product.stock ? null : () => context.read<ShopProvider>().add(item.product, variant: item.variant), icon: const Icon(Icons.add_circle_outline)), IconButton(tooltip: 'Remove', onPressed: () => context.read<ShopProvider>().remove(item.product, variant: item.variant), icon: const Icon(Icons.delete_outline)),
        ])])),
      ])))),
      const SizedBox(height: 12), Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        _priceRow('Subtotal', money(shop.subtotal)), const SizedBox(height: 8), _priceRow('Delivery', shop.delivery == 0 ? 'Free' : money(shop.delivery)), const Divider(height: 24), _priceRow('Total', money(shop.total), bold: true), const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: shop.checkingOut ? null : () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CheckoutScreen())),
          icon: const Icon(Icons.arrow_forward), label: const Text('Continue to checkout'))),
      ]))),
      if (shop.storageError != null) Padding(padding: const EdgeInsets.all(8), child: Text(shop.storageError!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
    ]);
  }
  Widget _priceRow(String label, String value, {bool bold = false}) => Row(children: [Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))), Flexible(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)))]);
}
