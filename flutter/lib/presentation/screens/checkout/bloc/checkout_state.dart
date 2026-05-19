import 'package:equatable/equatable.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

class CheckoutInitialState extends CheckoutState {
  const CheckoutInitialState();
}

class CheckoutLoadingState extends CheckoutState {
  const CheckoutLoadingState();
}

class CheckoutReadyState extends CheckoutState {
  final List<OrderItemEntity> items;
  final List<String> paymentMethods;
  final String selectedPaymentMethod;
  final String shippingAddress;
  final bool isSubmitting;

  const CheckoutReadyState({
    required this.items,
    required this.paymentMethods,
    required this.selectedPaymentMethod,
    required this.shippingAddress,
    this.isSubmitting = false,
  });

  double get totalAmount {
    return items.fold(0, (total, item) => total + item.subtotal);
  }

  CheckoutReadyState copyWith({
    List<OrderItemEntity>? items,
    List<String>? paymentMethods,
    String? selectedPaymentMethod,
    String? shippingAddress,
    bool? isSubmitting,
  }) {
    return CheckoutReadyState(
      items: items ?? this.items,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props {
    return [
      items,
      paymentMethods,
      selectedPaymentMethod,
      shippingAddress,
      isSubmitting,
    ];
  }
}

class CheckoutSuccessState extends CheckoutState {
  final OrderEntity order;

  const CheckoutSuccessState(this.order);

  @override
  List<Object?> get props => [order];
}

class CheckoutFailureState extends CheckoutState {
  final String errorMessage;

  const CheckoutFailureState(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
