import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum FeedStatus { loading, success, error }
enum ProductSort { curated, lowPrice, highPrice, rating }
class CatalogProvider extends ChangeNotifier {
  final ApiService api;
  final StorageService storage;
  CatalogProvider(this.api, this.storage) : _products = storage.catalog;
  List<Product> _products;
  FeedStatus status = FeedStatus.loading;
  String? error;
  String category = 'All', query = '';
  ProductSort sort = ProductSort.curated;
  Timer? _debounce;
  bool _busy = false;
  List<Product> get all => List.unmodifiable(_products);
  bool get hasCache => _products.isNotEmpty;
  List<String> get categories {
    final sorted = _products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...sorted];
  }
  List<Product> get visible {
    final q = query.toLowerCase().trim();
    final list = _products.where((p) => (category == 'All' || p.category == category) &&
      '${p.title} ${p.brand} ${p.category} ${p.description}'.toLowerCase().contains(q)).toList();
    switch (sort) {
      case ProductSort.curated: break;
      case ProductSort.lowPrice: list.sort((a,b) => a.salePrice.compareTo(b.salePrice)); break;
      case ProductSort.highPrice: list.sort((a,b) => b.salePrice.compareTo(a.salePrice)); break;
      case ProductSort.rating: list.sort((a,b) => b.rating.compareTo(a.rating)); break;
    }
    return list;
  }
  Future<void> load() async {
    if (_busy) return;
    _busy = true; status = FeedStatus.loading; error = null; notifyListeners();
    try {
      _products = await api.fetchProducts();
      if (!categories.contains(category)) category = 'All';
      status = FeedStatus.success;
      try { await storage.saveCatalog(_products); } catch (_) { /* Feed remains usable. */ }
    } catch (_) {
      status = FeedStatus.error; error = 'Could not connect. Check your internet and retry.';
    } finally { _busy = false; notifyListeners(); }
  }
  Future<Product> byId(int id) async {
    for (final p in _products) { if (p.id == id) return p; }
    return api.fetchProduct(id);
  }
  void setQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () { query = value; notifyListeners(); });
  }
  void setCategory(String value) { category = value; notifyListeners(); }
  void setSort(ProductSort value) { sort = value; notifyListeners(); }
  @override void dispose() { _debounce?.cancel(); super.dispose(); }
}
