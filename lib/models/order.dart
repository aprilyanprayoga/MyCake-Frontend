
class Order {
  final int id;
  final int userId;
  final String customerName;
  final String customerPhone;
  final int total;
  final String status;
  final String? pickupDate;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.total,
    required this.status,
    this.pickupDate,
    this.note,
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: _toInt(json['id']),
      userId: _toInt(json['userId']),
      customerName: json['customerName'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      total: _toInt(json['total']),
      status: json['status'] ?? '',
      pickupDate: json['pickupDate']?.toString(),
      note: json['note']?.toString(),
      createdAt: DateTime.tryParse(
        json['createdAt']?.toString() ?? '',
      ),
      updatedAt: DateTime.tryParse(
        json['updatedAt']?.toString() ?? '',
      ),
      items: (json['items'] as List? ?? [])
          .map(
            (item) => OrderItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class OrderItem {
  final int productId;
  final String name;
  final int qty;
  final int price;
  final int subtotal;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.price,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: Order._toInt(json['productId']),
      name: json['name'] ?? '',
      qty: Order._toInt(json['qty']),
      price: Order._toInt(json['price']),
      subtotal: Order._toInt(json['subtotal']),
    );
  }
}