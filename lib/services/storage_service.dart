import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/shop_order.dart';

class StorageService {
  final SharedPreferences prefs;
  const StorageService(this.prefs);
  bool get dark => prefs.getBool('dark_theme') ?? false;
  List<T> _read<T>(String key, T Function(Map<String, dynamic>) decode) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map((v) => decode(Map<String, dynamic>.from(v as Map))).toList();
    } catch (_) { return []; }
  }
  List<Product> get catalog => _read('catalog_v1', Product.fromJson);
  List<Product> get favorites => _read('favorites_v1', Product.fromJson);
  static const _checkoutKey = 'checkout_v2';
  Map<String, dynamic>? get _checkout {
    try {
      final raw = prefs.getString(_checkoutKey);
      if (raw == null) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) { return null; }
  }
  List<CartItem> get cart {
    try {
      final saved = _checkout;
      if (saved != null) return (saved['cart'] as List).map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) { /* Fall back to legacy cart. */ }
    return _read('cart_v1', CartItem.fromJson);
  }
  List<ShopOrder> get orders {
    try {
      return (_checkout?['orders'] as List? ?? []).map((e) => ShopOrder.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) { return []; }
  }
  Future<void> saveCheckout(List<CartItem> cart, List<ShopOrder> orders) async {
    final data = {'cart': cart.map((e) => e.toJson()).toList(),
      'orders': orders.map((e) => e.toJson()).toList()};
    if (!await prefs.setString(_checkoutKey, jsonEncode(data))) {
      throw StateError('Could not save bag and orders');
    }
  }
  Future<void> _write(String key, List<Map<String, dynamic>> data) async {
    if (!await prefs.setString(key, jsonEncode(data))) throw StateError('Could not save $key');
  }
  Future<void> saveDark(bool value) async {
    if (!await prefs.setBool('dark_theme', value)) throw StateError('Could not save theme');
  }
  Future<void> saveCatalog(List<Product> value) => _write('catalog_v1', value.map((p) => p.toJson()).toList());
  Future<void> saveFavorites(List<Product> value) => _write('favorites_v1', value.map((p) => p.toJson()).toList());
  Future<void> saveCart(List<CartItem> value) => saveCheckout(value, orders);
}
