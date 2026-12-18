import 'package:flutter/material.dart';
import '../services/contact_service.dart';

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton({super.key, this.message = 'Hello LUNA MODE! I have a question about the demo.', this.label = 'Write on WhatsApp'});
  final String message, label;

  Future<void> _open(BuildContext context) async {
    try {
      if (await ContactService.openWhatsApp(message)) return;
    } catch (_) { /* Show a usable fallback if WhatsApp cannot be opened. */ }
    if (!context.mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Open WhatsApp manually'),
      content: SelectableText('Contact: ${ContactService.displayPhone}\n'
        '${ContactService.whatsappUri(message)}'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ));
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => _open(context),
    icon: const Icon(Icons.chat_bubble_outline_rounded),
    label: Text(label),
    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF087C4F),
      foregroundColor: Colors.white),
  );
}

class ContactFooter extends StatelessWidget {
  const ContactFooter({super.key});

  void _faq(BuildContext context) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: const Text('Frequently asked questions'),
      content: const Text('How do I place an order?\nChoose a product, add it to your bag, enter the demonstration delivery details, and confirm.\n\n'
          'How do I download my receipt?\nOpen My orders, choose an order, and tap Download receipt.\n\n'
          'Is delivery real?\nNo. Delivery, tracking and payment are local simulations for a student project.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          final brand = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(10),
                child: Image.asset('assets/brand.png', width: 42, height: 42)),
              const SizedBox(width: 12),
              Expanded(child: Text('LUNA MODE', style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800, letterSpacing: 1))),
            ]),
            const SizedBox(height: 10),
            const Text('Discover your style, build your wardrobe and track your demo orders.'),
          ]);
          final support = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Need help?', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Questions about an order or delivery?'),
            const SizedBox(height: 10),
            const WhatsAppButton(),
            const SizedBox(height: 8),
            const SelectableText(ContactService.displayPhone),
            TextButton.icon(onPressed: () => _faq(context), icon: const Icon(Icons.help_outline),
              label: const Text('Help & FAQ')),
          ]);
          if (constraints.maxWidth >= 580) {
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: brand), const SizedBox(width: 30), Expanded(child: support),
            ]);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            brand, const SizedBox(height: 22), support,
          ]);
        }),
        const Divider(height: 30),
        Text('© LUNA MODE  ·  Student demo  ·  Catalog: DummyJSON',
          style: theme.textTheme.bodySmall),
      ]),
    );
  }
}
