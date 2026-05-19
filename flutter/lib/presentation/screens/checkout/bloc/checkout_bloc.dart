import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_event.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final IOrderUseCase orderUseCase;

  CheckoutBloc({required this.orderUseCase})
    : super(const CheckoutInitialState()) {
    on<LoadCheckoutEvent>(_onLoadCheckoutEvent);
    on<SelectPaymentMethodEvent>(_onSelectPaymentMethodEvent);
    on<UpdateShippingAddressEvent>(_onUpdateShippingAddressEvent);
    on<SubmitOrderEvent>(_onSubmitOrderEvent);
  }

  Future<void> _onLoadCheckoutEvent(
    LoadCheckoutEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutLoadingState());

    final result = await orderUseCase.getPaymentMethods();

    if (result is Success<List<String>, ApiError>) {
      final paymentMethods = result.value;
      emit(
        CheckoutReadyState(
          items: event.items,
          paymentMethods: paymentMethods,
          selectedPaymentMethod:
              paymentMethods.isNotEmpty ? paymentMethods.first : '',
          shippingAddress: event.shippingAddress,
        ),
      );
    } else if (result is Failure<List<String>, ApiError>) {
      emit(CheckoutFailureState(result.exception.errorCode));
    }
  }

  void _onSelectPaymentMethodEvent(
    SelectPaymentMethodEvent event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is! CheckoutReadyState) return;

    emit(currentState.copyWith(selectedPaymentMethod: event.paymentMethod));
  }

  void _onUpdateShippingAddressEvent(
    UpdateShippingAddressEvent event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is! CheckoutReadyState) return;

    emit(currentState.copyWith(shippingAddress: event.shippingAddress));
  }

  Future<void> _onSubmitOrderEvent(
    SubmitOrderEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CheckoutReadyState || currentState.isSubmitting) {
      return;
    }

    final validationMessage = _validate(currentState);
    if (validationMessage != null) {
      emit(CheckoutFailureState(validationMessage));
      emit(currentState);
      return;
    }

    emit(currentState.copyWith(isSubmitting: true));

    final request = CreateOrderRequest(
      items:
          currentState.items
              .map(
                (item) => CreateOrderItemRequest(
                  productId: item.productId,
                  quantity: item.quantity,
                  price: item.price,
                ),
              )
              .toList(),
      totalAmount: currentState.totalAmount,
      shippingAddress: currentState.shippingAddress,
      paymentMethod: currentState.selectedPaymentMethod,
    );

    final result = await orderUseCase.createOrder(request);

    if (result is Success<OrderEntity, ApiError>) {
      emit(CheckoutSuccessState(result.value));
    } else if (result is Failure<OrderEntity, ApiError>) {
      emit(CheckoutFailureState(result.exception.errorCode));
      emit(currentState.copyWith(isSubmitting: false));
    }
  }

  String? _validate(CheckoutReadyState state) {
    if (state.items.isEmpty) {
      return 'No items to checkout';
    }
    if (state.items.any((item) => item.quantity <= 0)) {
      return 'Invalid item quantity';
    }
    if (state.shippingAddress.trim().isEmpty) {
      return 'Shipping address is required';
    }
    if (state.selectedPaymentMethod.trim().isEmpty) {
      return 'Payment method is required';
    }
    return null;
  }
}
