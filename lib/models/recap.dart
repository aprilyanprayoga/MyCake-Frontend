
class Recap {
  final String? date;
  final String? from;
  final String? to;
  final int totalOrders;
  final int revenue;
  final List<RecapStatus> byStatus;
  final List<RecapProduct> products;
  final List<RecapDaily> daily;
  final List<RecapOrder> orders;

  Recap({
    this.date,
    this.from,
    this.to,
    required this.totalOrders,
    required this.revenue,
    required this.byStatus,
    required this.products,
    required this.daily,
    required this.orders,
  });

  factory Recap.fromJson(Map<String, dynamic> json) {
    return Recap(
      date: json['date']?.toString(),
      from: json['from']?.toString(),
      to: json['to']?.toString(),
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      byStatus: (json['byStatus'] as List? ?? [])
          .map((e) => RecapStatus.fromJson(e))
          .toList(),
      products: (json['products'] as List? ?? [])
          .map((e) => RecapProduct.fromJson(e))
          .toList(),
      daily: (json['daily'] as List? ?? [])
          .map((e) => RecapDaily.fromJson(e))
          .toList(),
      orders: (json['orders'] as List? ?? [])
          .map((e) => RecapOrder.fromJson(e))
          .toList(),
    );
  }
}

class RecapStatus {
  final String status;
  final int count;
  final int total;

  RecapStatus({
    required this.status,
    required this.count,
    required this.total,
  });

  factory RecapStatus.fromJson(Map<String, dynamic> json) {
    return RecapStatus(
      status: json['status']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class RecapProduct {
  final int productId;
  final String name;
  final int qty;
  final int subtotal;

  RecapProduct({
    required this.productId,
    required this.name,
    required this.qty,
    required this.subtotal,
  });

  factory RecapProduct.fromJson(Map<String, dynamic> json) {
    return RecapProduct(
      productId: (json['productId'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      qty: (json['qty'] as num?)?.toInt() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
    );
  }
}

class RecapDaily {
  final String date;
  final int orders;
  final int revenue;

  RecapDaily({
    required this.date,
    required this.orders,
    required this.revenue,
  });

  factory RecapDaily.fromJson(Map<String, dynamic> json) {
    return RecapDaily(
      date: json['date']?.toString() ?? '',
      orders: (json['orders'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
    );
  }
}

class RecapOrder {
  final int id;
  final String customerName;
  final String? customerPhone;
  final int total;
  final String status;
  final String pickupDate;
  final String createdAt;

  RecapOrder({
    required this.id,
    required this.customerName,
    this.customerPhone,
    required this.total,
    required this.status,
    required this.pickupDate,
    required this.createdAt,
  });

  factory RecapOrder.fromJson(Map<String, dynamic> json) {
    return RecapOrder(
      id: (json['id'] as num).toInt(),
      customerName: json['customerName']?.toString() ?? '',
      customerPhone: json['customerPhone']?.toString(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
      pickupDate: json['pickupDate']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}