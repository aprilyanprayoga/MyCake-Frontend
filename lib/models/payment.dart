class Payment {
  final int id;
  final int orderId;
  final String proofUrl;
  final String status;
  final String? rejectReason;
  final int? confirmedBy;
  final DateTime? confirmedAt;
  final DateTime? createdAt;

  final int orderTotal;
  final String orderStatus;
  final String? pickupDate;
  final String customerName;
  final String customerPhone;

  const Payment({
    required this.id,
    required this.orderId,
    required this.proofUrl,
    required this.status,
    this.rejectReason,
    this.confirmedBy,
    this.confirmedAt,
    this.createdAt,
    required this.orderTotal,
    required this.orderStatus,
    this.pickupDate,
    required this.customerName,
    required this.customerPhone,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: _toInt(json['id']),
      orderId: _toInt(json['orderId']),
      proofUrl: json['proofUrl']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      rejectReason: json['rejectReason']?.toString(),
      confirmedBy: json['confirmedBy'] == null
          ? null
          : _toInt(json['confirmedBy']),
      confirmedAt: DateTime.tryParse(
        json['confirmedAt']?.toString() ?? '',
      ),
      createdAt: DateTime.tryParse(
        json['createdAt']?.toString() ?? '',
      ),
      orderTotal: _toInt(json['orderTotal']),
      orderStatus: json['orderStatus']?.toString() ?? '',
      pickupDate: json['pickupDate']?.toString(),
      customerName: json['customerName']?.toString() ?? '',
      customerPhone: json['customerPhone']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
