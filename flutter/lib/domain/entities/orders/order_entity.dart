import 'package:equatable/equatable.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';

class OrderEntity extends Equatable {
  final int id;
  final int userId;
  final List<OrderItemEntity> items;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  final String status;

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.status,
  });

  @override
  List<Object> get props {
    return [
      id,
      userId,
      items,
      totalAmount,
      shippingAddress,
      paymentMethod,
      status,
    ];
  }
}
