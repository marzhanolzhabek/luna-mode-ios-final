import '../widgets/contact_footer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/shop_provider.dart';
import '../services/private_storage.dart';
import 'orders_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final _note = TextEditingController();
  final _secure = PrivateStorage();
  bool _loading = true, _visible = false, _saving = false;
  String? _error;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { final value = await _secure.readNote(); if (mounted) setState(() { _note.text = value; _error = null; }); }
    catch (_) { if (mounted) setState(() => _error = 'Secure storage unavailable. Try on a mobile device.'); }
    finally { if (mounted) setState(() => _loading = false); }
  }
  Future<void> _save({bool delete = false}) async {
    setState(() => _saving = true);
    try {
      if (delete) { await _secure.deleteNote(); if (mounted) _note.clear(); } else { await _secure.saveNote(_note.text); }
      if (mounted) { setState(() => _error = null); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(delete ? 'Private note deleted' : 'Private note securely saved'))); }
    } catch (_) { if (mounted) setState(() => _error = 'Could not update secure storage.'); }
    finally { if (mounted) setState(() => _saving = false); }
  }
  @override void dispose() { _note.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final dark = context.watch<ThemeProvider>().dark;
    final shop = context.watch<ShopProvider>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Center(child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/brand.png', width: 86, height: 86))), const SizedBox(height: 12), Text('LUNA MODE', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(letterSpacing: 4)), const SizedBox(height: 8), const Text('Your personal fashion space.', textAlign: TextAlign.center), const SizedBox(height: 24),
      Card(child: SwitchListTile(secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark appearance'), subtitle: const Text('Saved between launches'), value: dark, onChanged: (value) async {
        try { await context.read<ThemeProvider>().setDark(value); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save theme'))); }
      })),
      Card(child: ListTile(leading: const Icon(Icons.favorite_border), title: const Text('My collection'), subtitle: Text('${shop.favorites.length} favorites · ${shop.count} items in bag'))),
      Card(child: ListTile(leading: const Icon(Icons.receipt_long_outlined), title: const Text('My orders'),
        subtitle: Text('${shop.orders.length} demo orders'), trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const OrdersScreen())))),
      const SizedBox(height: 12), Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.lock_outline), title: Text('Private style note'), subtitle: Text('Encrypted device storage · Keychain / Android secure storage')),
        if (_loading) const Center(child: CircularProgressIndicator()) else ...[
          TextField(controller: _note, obscureText: !_visible, maxLength: 100, decoration: InputDecoration(hintText: 'Your private styling note', suffixIcon: IconButton(tooltip: 'Show or hide note', onPressed: () => setState(() => _visible = !_visible), icon: Icon(_visible ? Icons.visibility_off : Icons.visibility)))),
          Wrap(spacing: 8, children: [FilledButton(onPressed: _saving ? null : () => _save(), child: const Text('Save securely')), TextButton(onPressed: _saving ? null : () => _save(delete: true), child: const Text('Delete'))]),
        ],
        if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ]))),
      const SizedBox(height: 12), const ListTile(leading: Icon(Icons.info_outline), title: Text('About LUNA MODE'), subtitle: Text('Mobile development final · v1.0\nCatalog: DummyJSON · USD demo prices. No actual payments.')),
      const SizedBox(height: 16), const ContactFooter(),
    ]);
  }
}
