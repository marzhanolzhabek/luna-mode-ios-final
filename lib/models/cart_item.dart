import 'product.dart';

class CartItem {
  const CartItem(this.product, this.quantity, {this.variant = ''});
  final Product product;
  final int quantity;
  final String variant;
  double get total => product.salePrice * quantity;

  Map<String, dynamic> toJson() => {
    'product': product.toJson(), 'quantity': quantity, 'variant': variant,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    Product.fromJson(Map<String, dynamic>.from(json['product'] as Map)),
    (json['quantity'] as num).toInt(),
    variant: json['variant'] as String? ?? '',
  );
}
