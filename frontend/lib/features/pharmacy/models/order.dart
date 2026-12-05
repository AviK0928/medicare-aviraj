enum OrderStatus {
  pending('PENDING', 'Pending'),
  delivered('DELIVERED', 'Delivered'),
  cancelled('CANCELLED', 'Cancelled');

  const OrderStatus(this.api, this.label);
  final String api;
  final String label;

  static OrderStatus parse(String value) =>
      values.firstWhere((s) => s.api == value);
}

class OrderLine {
  OrderLine({
    required this.medicineId,
    required this.medicineName,
    required this.qty,
    required this.price,
    required this.lineTotal,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    medicineId: json['medicineId'] as int,
    medicineName: json['medicineName'] as String,
    qty: json['qty'] as int,
    price: (json['price'] as num).toDouble(),
    lineTotal: (json['lineTotal'] as num).toDouble(),
  );

  final int medicineId;
  final String medicineName;
  final int qty;
  final double price;
  final double lineTotal;
}

class Order {
  Order({
    required this.id,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
    required this.prescriptionId,
    required this.patientId,
    required this.patientName,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as int,
    status: OrderStatus.parse(json['status'] as String),
    totalAmount: (json['totalAmount'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    prescriptionId: json['prescriptionId'] as int?,
    patientId: json['patientId'] as int,
    patientName: json['patientName'] as String,
    items: [
      for (final e in json['items'] as List)
        OrderLine.fromJson(e as Map<String, dynamic>),
    ],
  );

  final int id;
  final OrderStatus status;
  final double totalAmount;
  final DateTime createdAt;
  final int? prescriptionId;
  final int patientId;
  final String patientName;
  final List<OrderLine> items;
}
