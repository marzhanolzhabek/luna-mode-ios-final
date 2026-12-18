import '../services/pdf_export_service.dart';
import '../widgets/pdf_action_button.dart';
import '../widgets/contact_footer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_order.dart';
import '../providers/shop_provider.dart';
import '../widgets/brand_theme.dart';
import '../widgets/product_image.dart';
import '../widgets/state_panel.dart';

String _date(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopProvider>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: orders.isEmpty ? const StatePanel(icon: Icons.local_shipping_outlined,
        title: 'No orders yet', message: 'Your demo orders will appear here after checkout.') :
      ListView.separated(padding: const EdgeInsets.all(16), itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final order = orders[i];
          return Card(child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined), title: Text('Order ${order.id.substring(3)}'),
            subtitle: Text('${_date(order.createdAt)} · ${order.items.length} lines · ${order.status}\n${money(order.total)}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order))),
          ));
        }),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.order, this.confirmed = false});
  final ShopOrder order;
  final bool confirmed;
  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final order = shop.orders.firstWhere((item) => item.id == this.order.id, orElse: () => this.order);
    final colors = Theme.of(context).colorScheme;
    const steps = ['Confirmed', 'Preparing', 'Out for delivery', 'Delivered'];
    final step = steps.indexOf(order.status);
    return Scaffold(appBar: AppBar(title: Text(confirmed ? 'Order confirmed' : 'Order details')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
          color: colors.primaryContainer, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.check_circle_outline, size: 46, color: colors.onPrimaryContainer),
            const SizedBox(height: 12),
            Text('Your demo order is saved.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: colors.onPrimaryContainer)),
            const SizedBox(height: 6),
            Text(order.id, style: TextStyle(color: colors.onPrimaryContainer)),
            const SizedBox(height: 10),
            Chip(label: Text(order.status)),
            Text('No real payment or shipment.', style: TextStyle(color: colors.onPrimaryContainer)),
          ])),
        const SizedBox(height: 18),
        Text('Items', style: Theme.of(context).textTheme.titleLarge),
        ...order.items.map((item) => Card(child: ListTile(
          leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(
            width: 52, height: 56, child: ProductImage(item.product.thumbnail))),
          title: Text(item.product.title),
          subtitle: Text('Qty ${item.quantity}${item.variant.isEmpty ? '' : ' · ${item.variant}'}'),
          trailing: Text(money(item.total)),
        ))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Delivery', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(order.details.name),
            Text(order.details.phone),
            Text(order.details.address),
            if (order.details.note.isNotEmpty) Text(order.details.note),
            const SizedBox(height: 8),
            Text('${order.method} · ${order.payment}'),
            const Divider(),
            Text('Subtotal: ${money(order.subtotal)}'),
            Text('Delivery: ${order.delivery == 0 ? 'Free' : money(order.delivery)}'),
            const SizedBox(height: 8),
            Text('Total: ${money(order.total)}', style: Theme.of(context).textTheme.titleLarge),
          ]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Order tracking · Demo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...steps.asMap().entries.map((entry) => Padding(padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(entry.key <= step ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: entry.key <= step ? colors.primary : colors.outline),
                const SizedBox(width: 10),
                Expanded(child: Text(entry.value, style: TextStyle(fontWeight: entry.key == step ? FontWeight.bold : FontWeight.normal))),
              ]))),
            if (step >= 0 && step < steps.length - 1)
              OutlinedButton(onPressed: shop.checkingOut ? null : () async {
                final saved = await context.read<ShopProvider>().advanceOrder(order.id);
                if (!saved && context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not update status. Please retry.')));
              }, child: const Text('Simulate next delivery step')),
            const Text('Status updates are local simulations, not live courier tracking.'),
          ]))),
        const SizedBox(height: 16),
        PdfActionButton(label: 'Download receipt (PDF)', onSave: () async =>
          PdfExportService.save(await PdfExportService.receipt(order), 'LUNA-${order.id}')),
        const SizedBox(height: 10),
        WhatsAppButton(message: 'Hello LUNA MODE! I have a question about demo order ${order.id}.',
          label: 'Ask about this order'),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Done')), 
        const SizedBox(height: 20), const ContactFooter(),
      ])),
    );
  }
}
