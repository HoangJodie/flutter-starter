import 'package:equatable/equatable.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class LoadCheckoutEvent extends CheckoutEvent {
  final List<OrderItemEntity> items;
  final String shippingAddress;

  const LoadCheckoutEvent({
    required this.items,
    required this.shippingAddress,
  });

  @override
  List<Object?> get props => [items, shippingAddress];
}

class SelectPaymentMethodEvent extends CheckoutEvent {
  final String paymentMethod;

  const SelectPaymentMethodEvent(this.paymentMethod);

  @override
  List<Object?> get props => [paymentMethod];
}

class UpdateShippingAddressEvent extends CheckoutEvent {
  final String shippingAddress;

  const UpdateShippingAddressEvent(this.shippingAddress);

  @override
  List<Object?> get props => [shippingAddress];
}

class SubmitOrderEvent extends CheckoutEvent {
  const SubmitOrderEvent();
}
