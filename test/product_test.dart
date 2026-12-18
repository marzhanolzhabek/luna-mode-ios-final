import 'package:flutter_test/flutter_test.dart';
import 'package:luna_mode_final/models/product.dart';
import 'package:luna_mode_final/providers/shop_provider.dart';
import 'package:luna_mode_final/providers/theme_provider.dart';
import 'package:luna_mode_final/services/storage_service.dart';
import 'package:luna_mode_final/services/api_service.dart';
import 'package:luna_mode_final/providers/catalog_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';

const sample = {'id': 1, 'title': 'Dress', 'price': 100, 'stock': 2, 'category': 'womens-dresses', 'discountPercentage': 10};
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('JSON accepts integer and double prices; discount and roundtrip', () {
    final p = Product.fromJson(sample);
    expect(p.price, 100.0); expect(p.salePrice, 90.0);
    expect(Product.fromJson({...sample, 'price': 12.5}).price, 12.5);
    expect(Product.fromJson(p.toJson()).title, 'Dress');
  });
  test('Cart count, stock guard, favorites, theme survive provider recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final p = Product.fromJson(sample);
    final shop = ShopProvider(storage);
    expect(await shop.add(p), true); expect(await shop.add(p), true); expect(await shop.add(p), false);
    await shop.toggleFavorite(p);
    final theme = ThemeProvider(storage); await theme.setDark(true);
    final restored = ShopProvider(storage);
    expect(restored.count, 2); expect(restored.total, 180); expect(restored.isFavorite(1), true);
    expect(ThemeProvider(storage).dark, true);
    await restored.decrease(p); expect(restored.count, 1); expect(restored.total, 95);
  });
  test('Network success, offline cache and retry', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    var fail = false;
    final api = ApiService(client: MockClient((_) async => fail ? http.Response('error', 500) : http.Response(jsonEncode({'products': [sample]}), 200)));
    final catalog = CatalogProvider(api, storage);
    final states = <FeedStatus>[]; catalog.addListener(() => states.add(catalog.status));
    await catalog.load(); expect(states, containsAllInOrder([FeedStatus.loading, FeedStatus.success]));
    expect(storage.catalog.single.id, 1);
    fail = true; await catalog.load(); expect(catalog.status, FeedStatus.error); expect(catalog.hasCache, true);
    fail = false; await catalog.load(); expect(catalog.status, FeedStatus.success);
    catalog.dispose();
  });
}
