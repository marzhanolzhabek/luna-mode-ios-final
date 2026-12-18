import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_order.dart';
import '../providers/shop_provider.dart';
import '../widgets/brand_theme.dart';
import 'orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _street = TextEditingController();
  final _house = TextEditingController();
  final _apartment = TextEditingController();
  final _note = TextEditingController();
  String _method = 'Standard', _payment = 'Pay on delivery (demo)';

  @override
  void dispose() {
    for (final controller in [_name, _phone, _city, _street, _house, _apartment, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label, {
    bool mandatory = true, TextInputType? keyboard, String? hint, bool phone = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: controller, keyboardType: keyboard,
      textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: label, hintText: hint),
      validator: !mandatory ? null : (value) {
        if (value == null || value.trim().isEmpty) return 'Please enter $label';
        if (phone && value.replaceAll(RegExp(r'[^0-9]'), '').length < 7) return 'Enter a demo phone number';
        return null;
      }),
  );

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final provider = context.read<ShopProvider>();
    final order = await provider.placeOrder(
      DeliveryDetails(name: _name.text.trim(), phone: _phone.text.trim(),
        city: _city.text.trim(), street: _street.text.trim(), house: _house.text.trim(),
        apartment: _apartment.text.trim(), note: _note.text.trim()),
      method: _method, payment: _payment,
    );
    if (!mounted) return;
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(provider.storageError ?? 'Your bag is empty.')));
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => OrderDetailScreen(order: order, confirmed: true)));
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final colors = Theme.of(context).colorScheme;
    final fee = shop.shippingFee(_method);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(child: Form(key: _form, child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32), children: [
          Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF392C39), Color(0xFF895769)]),
                borderRadius: BorderRadius.circular(24)), child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('DELIVERY DETAILS', style: TextStyle(color: Color(0xFFEAD0A7), letterSpacing: 2, fontSize: 12)),
                    SizedBox(height: 8),
                    Text('Make it yours.', style: TextStyle(fontSize: 30, color: Colors.white)),
                    SizedBox(height: 6),
                    Text('Student demo. Please use fictional contact details. No real shipment or payment.', style: TextStyle(color: Colors.white70)),
                  ])),
              const SizedBox(height: 22),
              Text('Contact & address', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _field(_name, 'Full name', hint: 'Demo Customer'),
              _field(_phone, 'Phone number', keyboard: TextInputType.phone, phone: true, hint: '+7 700 000 0000'),
              _field(_city, 'City', hint: 'Almaty'),
              _field(_street, 'Street', hint: 'Example Street'),
              _field(_house, 'House / building'),
              _field(_apartment, 'Apartment (optional)', mandatory: false),
              _field(_note, 'Delivery note (optional)', mandatory: false),
              const SizedBox(height: 8),
              Text('Delivery method', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ChoiceChip(label: Text('Standard · ${shop.delivery == 0 ? 'Free' : money(shop.delivery)}'),
                  selected: _method == 'Standard', onSelected: (_) => setState(() => _method = 'Standard')),
                ChoiceChip(label: const Text('Express · \$12'), selected: _method == 'Express',
                  onSelected: (_) => setState(() => _method = 'Express')),
              ]),
              const SizedBox(height: 6),
              Text(_method == 'Express' ? 'Demo estimate: 1–2 days' : 'Demo estimate: 3–5 days',
                style: TextStyle(color: colors.onSurfaceVariant)),
              const SizedBox(height: 22),
              Text('Payment method', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: ['Pay on delivery (demo)', 'Online payment (demo)'].map((method) =>
                ChoiceChip(label: Text(method), selected: _payment == method,
                  onSelected: (_) => setState(() => _payment = method))).toList()),
              const SizedBox(height: 8),
              const Text('No card information is collected.'),
              const SizedBox(height: 18),
              Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  _line('${shop.count} items', money(shop.subtotal)),
                  _line('Delivery', fee == 0 ? 'Free' : money(fee)),
                  const Divider(height: 24),
                  _line('Total', money(shop.subtotal + fee), bold: true),
                ]))),
              if (shop.storageError != null) Padding(
                padding: const EdgeInsets.all(8), child: Text(shop.storageError!, style: TextStyle(color: colors.error))),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: shop.checkingOut || shop.count == 0 ? null : _submit,
                icon: shop.checkingOut ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_circle_outline),
                label: Text(shop.checkingOut ? 'Saving order…' : 'Place demo order')),
            ]))),
        ],
      ))),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))),
    ]),
  );
}
