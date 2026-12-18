import 'cart_item.dart';

class DeliveryDetails {
  const DeliveryDetails({
    required this.name, required this.phone, required this.city,
    required this.street, required this.house, this.apartment = '',
    this.note = '',
  });
  final String name, phone, city, street, house, apartment, note;
  String get address => '$city, $street, $house${apartment.isEmpty ? '' : ', apt. $apartment'}';

  Map<String, dynamic> toJson() => {
    'name': name, 'phone': phone, 'city': city, 'street': street,
    'house': house, 'apartment': apartment, 'note': note,
  };
  factory DeliveryDetails.fromJson(Map<String, dynamic> json) => DeliveryDetails(
    name: json['name'] as String? ?? '', phone: json['phone'] as String? ?? '',
    city: json['city'] as String? ?? '', street: json['street'] as String? ?? '',
    house: json['house'] as String? ?? '', apartment: json['apartment'] as String? ?? '',
    note: json['note'] as String? ?? '',
  );
}

class ShopOrder {
  ShopOrder({
    required this.id, required this.createdAt, required List<CartItem> items,
    required this.details, required this.method, required this.payment,
    required this.delivery, this.status = 'Confirmed',
  }) : items = List.unmodifiable(items);
  final String id, method, payment, status;
  final DateTime createdAt;
  final List<CartItem> items;
  final DeliveryDetails details;
  final double delivery;
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  double get total => subtotal + delivery;

  ShopOrder withStatus(String value) => ShopOrder(id: id, createdAt: createdAt,
    items: items, details: details, method: method, payment: payment, delivery: delivery, status: value);

  Map<String, dynamic> toJson() => {
    'id': id, 'createdAt': createdAt.toIso8601String(),
    'items': items.map((e) => e.toJson()).toList(), 'details': details.toJson(),
    'method': method, 'payment': payment, 'delivery': delivery, 'status': status,
  };
  factory ShopOrder.fromJson(Map<String, dynamic> json) => ShopOrder(
    id: json['id'] as String, createdAt: DateTime.parse(json['createdAt'] as String),
    items: (json['items'] as List).map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    details: DeliveryDetails.fromJson(Map<String, dynamic>.from(json['details'] as Map)),
    method: json['method'] as String, payment: json['payment'] as String,
    delivery: (json['delivery'] as num).toDouble(), status: json['status'] as String? ?? 'Confirmed',
  );
}
