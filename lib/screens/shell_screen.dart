import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_provider.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'settings_screen.dart';
import 'orders_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  @override State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  static const _pages = [HomeScreen(), FavoritesScreen(), CartScreen(), SettingsScreen()];

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 1000 &&
        MediaQuery.textScalerOf(context).scale(14) <= 17;
    final shop = context.watch<ShopProvider>();
    final destinations = [
      const NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
      NavigationDestination(icon: Badge(isLabelVisible: shop.favorites.isNotEmpty, label: Text('${shop.favorites.length}'), child: const Icon(Icons.favorite_border)), label: 'Wishlist'),
      NavigationDestination(icon: Badge(isLabelVisible: shop.count > 0, label: Text('${shop.count}'), child: const Icon(Icons.shopping_bag_outlined)), label: 'Bag'),
      const NavigationDestination(icon: Icon(Icons.person_outline), label: 'My space'),
    ];
    void openOrders() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const OrdersScreen()));

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: wide ? 80 : 64,
        titleSpacing: wide ? 24 : 12,
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/brand.png', width: 38, height: 38),
          ),
          const SizedBox(width: 10),
          Flexible(child: Text('LUNA MODE', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2))),
        ]),
        actions: [
          if (wide)
            for (var i = 0; i < destinations.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: () => _select(i),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    foregroundColor: _index == i ? colors.primary : colors.onSurfaceVariant,
                    backgroundColor: _index == i ? colors.primary.withAlpha(20) : Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
                  icon: destinations[i].icon,
                  label: Text(destinations[i].label),
                ),
              ),
          if (wide) TextButton.icon(onPressed: openOrders, icon: const Icon(Icons.receipt_long_outlined), label: const Text('Orders'))
          else IconButton(tooltip: 'My orders', onPressed: openOrders, icon: Badge(
            isLabelVisible: shop.orders.isNotEmpty, label: Text('${shop.orders.length}'), child: const Icon(Icons.receipt_long_outlined))),
          if (!wide) IconButton(tooltip: 'Open bag', onPressed: () => _select(2), icon: Badge(
            isLabelVisible: shop.count > 0, label: Text('${shop.count}'), child: const Icon(Icons.shopping_bag_outlined))),

          SizedBox(width: wide ? 24 : 6),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [colors.surface, colors.primary.withAlpha(10), colors.surface])),
        child: SafeArea(top: false, bottom: false,
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: SizedBox.expand(child: IndexedStack(index: _index, children: [
              for (var i = 0; i < _pages.length; i++)
                HeroMode(enabled: _index == i, child: _pages[i]),
            ])),
          )),
        ),
      ),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: destinations,
      ),
    );
  }
}
