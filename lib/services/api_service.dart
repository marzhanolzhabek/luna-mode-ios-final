import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  final http.Client? client;
  const ApiService({this.client});
  static const categories = {'womens-dresses', 'womens-bags', 'womens-shoes',
    'womens-jewellery', 'tops', 'mens-shirts', 'mens-shoes', 'mens-watches',
    'womens-watches', 'sunglasses', 'beauty', 'fragrances'};
  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.https('dummyjson.com', path, query);
    final response = await (client == null ? http.get(uri) : client!.get(uri))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Server returned ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }
  Future<List<Product>> fetchProducts() async {
    final json = await _get('/products', {'limit': '0'}) as Map<String, dynamic>;
    return (json['products'] as List).map((p) => Product.fromJson(Map<String, dynamic>.from(p as Map)))
        .where((p) => categories.contains(p.category)).toList();
  }
  Future<Product> fetchProduct(int id) async => Product.fromJson(
    Map<String, dynamic>.from(await _get('/products/$id') as Map));
}
