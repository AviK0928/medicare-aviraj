class Medicine {
  Medicine({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.stock,
    required this.expiryDate,
    required this.lowStock,
    required this.outOfStock,
    required this.expired,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as int,
    name: json['name'] as String,
    category: json['category'] as String,
    description: json['description'] as String? ?? '',
    price: (json['price'] as num).toDouble(),
    stock: json['stock'] as int,
    expiryDate: DateTime.parse(json['expiryDate'] as String),
    lowStock: json['lowStock'] as bool,
    outOfStock: json['outOfStock'] as bool,
    expired: json['expired'] as bool,
  );

  final int id;
  final String name;
  final String category;
  final String description;
  final double price;
  final int stock;
  final DateTime expiryDate;
  final bool lowStock;
  final bool outOfStock;
  final bool expired;

  bool get orderable => !outOfStock && !expired;
}
