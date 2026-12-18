import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:luna_mode_final/models/product.dart';
import 'package:luna_mode_final/models/shop_order.dart';
import 'package:luna_mode_final/providers/shop_provider.dart';
import 'package:luna_mode_final/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Size-specific cart, order, tracking and empty bag persist', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final shop = ShopProvider(storage);
    final product = Product.fromJson({'id': 7, 'title': 'Demo dress', 'price': 60, 'stock': 2});
    expect(await shop.add(product, variant: 'Size S'), isTrue);
    expect(await shop.add(product, variant: 'Size M'), isTrue);
    expect(await shop.add(product, variant: 'Size S'), isFalse);
    expect(shop.count, 2);
    expect(shop.cart.length, 2);
    expect(shop.delivery, 0);
    const address = DeliveryDetails(name: 'Demo Customer', phone: '7000000000',
      city: 'Almaty', street: 'Example', house: '1');
    final order = (await shop.placeOrder(address, method: 'Express', payment: 'Online payment (demo)'))!;
    expect(order.total, 132.0);
    expect(shop.count, 0);
    expect(shop.orders.single.details.city, 'Almaty');
    expect(await shop.advanceOrder(order.id), isTrue);
    final restored = ShopProvider(storage);
    expect(restored.count, 0);
    expect(restored.orders.single.status, 'Preparing');
    expect(restored.orders.single.items.first.variant, 'Size S');
    expect(restored.orders.single.details.address, 'Almaty, Example, 1');
  });
}
