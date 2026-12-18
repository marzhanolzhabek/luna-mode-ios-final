import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/shop_order.dart';
import '../services/storage_service.dart';

class ShopProvider extends ChangeNotifier {
  ShopProvider(this.storage)
      : _cart = storage.cart, _favorites = storage.favorites, _orders = storage.orders;
  final StorageService storage;
  List<CartItem> _cart;
  List<Product> _favorites;
  List<ShopOrder> _orders;
  List<CartItem> get cart => List.unmodifiable(_cart);
  List<Product> get favorites => List.unmodifiable(_favorites);
  List<ShopOrder> get orders => List.unmodifiable(_orders);
  int get count => _cart.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _cart.fold(0.0, (sum, i) => sum + i.total);
  double get delivery => count == 0 || subtotal >= 100 ? 0 : 5;
  double get total => subtotal + delivery;
  bool isFavorite(int id) => _favorites.any((p) => p.id == id);
  int quantity(int id) => _cart.where((i) => i.product.id == id).fold(0, (s,i) => s + i.quantity);
  int variantQuantity(int id, String variant) => _cart.where((i) =>
    i.product.id == id && i.variant == variant).fold(0, (s,i) => s + i.quantity);
  String? storageError;
  bool _checkingOut = false;
  bool get checkingOut => _checkingOut;
  Future<void> _pendingCartWrite = Future<void>.value();

  Future<void> _persist(Future<void> Function() action) async {
    try { await action(); storageError = null; }
    catch (_) { storageError = 'Changes could not be saved on this device.'; }
    notifyListeners();
  }
  Future<void> _persistCart() {
    // Serialize writes so a rapid series of taps cannot leave an older snapshot on disk.
    final snapshot = List<CartItem>.of(_cart);
    _pendingCartWrite = _pendingCartWrite.then((_) =>
      _persist(() => storage.saveCheckout(snapshot, _orders)));
    return _pendingCartWrite;
  }
  Future<void> toggleFavorite(Product p) async {
    _favorites = isFavorite(p.id) ? _favorites.where((v) => v.id != p.id).toList() : [..._favorites, p];
    notifyListeners(); await _persist(() => storage.saveFavorites(_favorites));
  }
  Future<bool> add(Product p, {String variant = ''}) async {
    if (_checkingOut || quantity(p.id) >= p.stock) return false;
    final old = variantQuantity(p.id, variant);
    _cart = [..._cart.where((i) => i.product.id != p.id || i.variant != variant),
      CartItem(p, old + 1, variant: variant)];
    notifyListeners(); await _persistCart(); return true;
  }
  Future<void> decrease(Product p, {String variant = ''}) async {
    if (_checkingOut) return;
    final old = variantQuantity(p.id, variant);
    if (old == 0) return;
    _cart = _cart.map((i) => i.product.id == p.id && i.variant == variant
      ? CartItem(i.product, old - 1, variant: i.variant) : i).where((i) => i.quantity > 0).toList();
    notifyListeners(); await _persistCart();
  }
  Future<void> remove(Product p, {String variant = ''}) async {
    if (_checkingOut) return;
    _cart = _cart.where((i) => i.product.id != p.id || i.variant != variant).toList();
    notifyListeners(); await _persistCart();
  }
  Future<void> clear() async {
    if (_checkingOut) return;
    _cart = []; notifyListeners(); await _persistCart();
  }

  double shippingFee(String method) => count == 0 ? 0 : method == 'Express' ? 12 : delivery;

  Future<ShopOrder?> placeOrder(DeliveryDetails details, {required String method, required String payment}) async {
    if (_checkingOut || _cart.isEmpty) return null;
    _checkingOut = true;
    notifyListeners();
    try {
      await _pendingCartWrite;
      final now = DateTime.now();
      final order = ShopOrder(id: 'LM-${now.microsecondsSinceEpoch}', createdAt: now,
        items: _cart, details: details, method: method, payment: payment, delivery: shippingFee(method));
      final updated = [order, ..._orders];
      // Save the new order and empty bag together, before updating visible state.
      await storage.saveCheckout([], updated);
      _orders = updated; _cart = []; storageError = null;
      return order;
    } catch (_) {
      storageError = 'Order could not be saved. Your bag is still here. Please retry.';
      return null;
    } finally {
      _checkingOut = false;
      notifyListeners();
    }
  }

  Future<bool> advanceOrder(String id) async {
    if (_checkingOut) return false;
    const steps = ['Confirmed', 'Preparing', 'Out for delivery', 'Delivered'];
    final index = _orders.indexWhere((order) => order.id == id);
    if (index < 0) return false;
    final step = steps.indexOf(_orders[index].status);
    if (step < 0 || step >= steps.length - 1) return false;
    _checkingOut = true; notifyListeners();
    try {
      await _pendingCartWrite;
      final updated = List<ShopOrder>.of(_orders);
      updated[index] = updated[index].withStatus(steps[step + 1]);
      await storage.saveCheckout(_cart, updated);
      _orders = updated; storageError = null;
      return true;
    } catch (_) {
      storageError = 'Could not update order status.';
      return false;
    } finally { _checkingOut = false; notifyListeners(); }
  }
}
