import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:luna_mode_final/providers/catalog_provider.dart';
import 'package:luna_mode_final/providers/shop_provider.dart';
import 'package:luna_mode_final/screens/home_screen.dart';
import 'package:luna_mode_final/screens/detail_screen.dart';
import 'package:luna_mode_final/screens/cart_screen.dart';
import 'package:luna_mode_final/screens/checkout_screen.dart';
import 'package:luna_mode_final/services/api_service.dart';
import 'package:luna_mode_final/services/storage_service.dart';

void main() {
  testWidgets('Catalog, detail and cart render at phone and tablet widths', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final api = ApiService(client: MockClient((_) async => http.Response(jsonEncode({'products': [{'id': 1, 'title': 'Long fashion product title', 'price': 49.99, 'stock': 3, 'category': 'womens-dresses', 'description': 'A demo product'}]}), 200)));
    final catalog = CatalogProvider(api, storage);
    await catalog.load();
    final shop = ShopProvider(storage);
    await shop.add(catalog.all.single);
    addTearDown(() async { await tester.binding.setSurfaceSize(null); catalog.dispose(); shop.dispose(); });
    for (final size in [const Size(320, 640), const Size(800, 1000)]) {
      await tester.binding.setSurfaceSize(size);
      for (final screen in <Widget>[const HomeScreen(), DetailScreen(product: catalog.all.single), const CartScreen(), const CheckoutScreen()]) {
        await tester.pumpWidget(MultiProvider(providers: [ChangeNotifierProvider.value(value: catalog), ChangeNotifierProvider.value(value: shop)], child: MaterialApp(home: Scaffold(body: screen))));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });
}
