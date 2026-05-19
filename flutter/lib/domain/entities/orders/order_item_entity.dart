import 'package:equatable/equatable.dart';

class OrderItemEntity extends Equatable {
  final int productId;
  final int quantity;
  final double price;

  const OrderItemEntity({
    required this.productId,
    required this.quantity,
    required this.price,
  });

  double get subtotal => price * quantity;

  @override
  List<Object> get props => [productId, quantity, price];
}
