class SaleItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;

  SaleItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'price': price,
        'quantity': quantity,
      };
}

class Sale {
  final String id;
  final List<SaleItem> items;
  final double total;
  final String cashierId;
  final String cashierName;
  final DateTime createdAt;

  Sale({
    required this.id,
    required this.items,
    required this.total,
    required this.cashierId,
    required this.cashierName,
    required this.createdAt,
  });

  factory Sale.fromMap(String id, Map<String, dynamic> map) {
    return Sale(
      id: id,
      items: (map['items'] as List<dynamic>? ?? [])
          .map((i) => SaleItem(
                productId: i['productId'],
                name: i['name'],
                price: (i['price'] as num).toDouble(),
                quantity: (i['quantity'] as num).toInt(),
              ))
          .toList(),
      total: (map['total'] ?? 0).toDouble(),
      cashierId: map['cashierId'] ?? '',
      cashierName: map['cashierName'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'items': items.map((i) => i.toMap()).toList(),
        'total': total,
        'cashierId': cashierId,
        'cashierName': cashierName,
        'createdAt': createdAt.toIso8601String(),
      };
}
