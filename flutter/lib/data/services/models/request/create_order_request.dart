class CreateOrderRequest {
  final List<CreateOrderItemRequest> items;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;

  const CreateOrderRequest({
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
  });

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
    };
  }
}

class CreateOrderItemRequest {
  final int productId;
  final int quantity;
  final double price;

  const CreateOrderItemRequest({
    required this.productId,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
      'price': price,
    };
  }
}
