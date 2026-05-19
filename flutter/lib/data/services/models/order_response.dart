class OrderResponse {
  final bool status;
  final Order? data;
  final String? errorMessage;

  const OrderResponse({
    required this.status,
    required this.data,
    this.errorMessage,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final error = json['error'] as Map<String, dynamic>?;
    final data = json['data'] as Map<String, dynamic>?;

    return OrderResponse(
      status: json['status'] as bool? ?? false,
      data: data != null ? Order.fromJson(data) : null,
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}

class OrdersResponse {
  final bool status;
  final List<Order> data;
  final String? errorMessage;

  const OrdersResponse({
    required this.status,
    required this.data,
    this.errorMessage,
  });

  factory OrdersResponse.fromJson(Map<String, dynamic> json) {
    final error = json['error'] as Map<String, dynamic>?;
    final dataList = (json['data'] as List<dynamic>?) ?? [];

    return OrdersResponse(
      status: json['status'] as bool? ?? false,
      data:
          dataList
              .whereType<Map<String, dynamic>>()
              .map((item) => Order.fromJson(item))
              .toList(),
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
    );
  }
}

class Order {
  final int id;
  final int userId;
  final List<OrderItem> items;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  final String status;

  const Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final dataList =
        (json['items'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

    return Order(
      id: json['id'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      items: dataList.map((item) => OrderItem.fromJson(item)).toList(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      shippingAddress: json['shippingAddress'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }
}

class OrderItem {
  final int productId;
  final int quantity;
  final double price;

  const OrderItem({
    required this.productId,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }
}
