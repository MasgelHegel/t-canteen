class OrderItemModel {
  final int? id;
  final int orderId;
  final int menuItemId;
  final String menuItemName;
  final double price;
  int quantity;

  OrderItemModel({
    this.id,
    required this.orderId,
    required this.menuItemId,
    required this.menuItemName,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'orderId': orderId,
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'price': price,
      'quantity': quantity,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'],
      orderId: map['orderId'],
      menuItemId: map['menuItemId'],
      menuItemName: map['menuItemName'],
      price: map['price'],
      quantity: map['quantity'],
    );
  }
}

class OrderModel {
  final int? id;
  final int userId;
  final String campusBranch;
  final String status; // 'pending', 'confirmed', 'ready', 'completed'
  final double totalPrice;
  final String createdAt;
  final String? note;
  final String paymentMethod; // 'qris', 'cash', 'ewallet'
  final String paymentStatus; // 'unpaid', 'paid'
  List<OrderItemModel> items;

  OrderModel({
    this.id,
    required this.userId,
    required this.campusBranch,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    this.note,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'unpaid',
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'userId': userId,
      'campusBranch': campusBranch,
      'status': status,
      'totalPrice': totalPrice,
      'createdAt': createdAt,
      'note': note,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      userId: map['userId'],
      campusBranch: map['campusBranch'],
      status: map['status'],
      totalPrice: map['totalPrice'],
      createdAt: map['createdAt'],
      note: map['note'],
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'unpaid',
    );
  }
}
