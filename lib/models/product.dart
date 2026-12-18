class Product {
  final int id;
  final String title, description, category, thumbnail, brand;
  final double price, rating, discount;
  final int stock;
  final List<String> images;

  const Product({required this.id, required this.title, required this.description,
    required this.category, required this.thumbnail, required this.brand,
    required this.price, required this.rating, required this.discount,
    required this.stock, required this.images});

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String? ?? 'Untitled',
    description: json['description'] as String? ?? '',
    category: json['category'] as String? ?? 'other',
    thumbnail: json['thumbnail'] as String? ?? '',
    brand: json['brand'] as String? ?? 'Luna edit',
    price: (json['price'] as num).toDouble(),
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    discount: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    images: List.unmodifiable((json['images'] as List? ?? []).whereType<String>()),
  );

  double get salePrice => (price * (1 - discount.clamp(0, 100) / 100) * 100).round() / 100;
  List<String> get photos => images.isNotEmpty ? images : [thumbnail];
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'description': description,
    'category': category, 'thumbnail': thumbnail, 'brand': brand, 'price': price,
    'rating': rating, 'discountPercentage': discount, 'stock': stock, 'images': images};
}
