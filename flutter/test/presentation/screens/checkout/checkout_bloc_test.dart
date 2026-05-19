import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_bloc.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_event.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_state.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderUseCase implements IOrderUseCase {
  Result<List<String>, ApiError> paymentMethodsResult =
      const Success(['credit_card', 'paypal']);
  Result<OrderEntity, ApiError> createOrderResult = const Success(
    OrderEntity(
      id: 1,
      userId: 3,
      items: [],
      totalAmount: 99.99,
      shippingAddress: '123 Main St',
      paymentMethod: 'credit_card',
      status: 'pending',
    ),
  );
  Result<List<OrderEntity>, ApiError> ordersResult = const Success([]);
  CreateOrderRequest? capturedRequest;

  @override
  Future<Result<List<String>, ApiError>> getPaymentMethods() async {
    return paymentMethodsResult;
  }

  @override
  Future<Result<List<OrderEntity>, ApiError>> getOrders() async {
    return ordersResult;
  }

  @override
  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  ) async {
    capturedRequest = request;
    return createOrderResult;
  }
}

void main() {
  const item = OrderItemEntity(productId: 1, quantity: 2, price: 99.99);

  group('CheckoutBloc', () {
    blocTest<CheckoutBloc, CheckoutState>(
      'emits loading and ready when payment methods load',
      build: () => CheckoutBloc(orderUseCase: FakeOrderUseCase()),
      act:
          (bloc) => bloc.add(
            const LoadCheckoutEvent(
              items: [item],
              shippingAddress: '123 Main St',
            ),
          ),
      expect:
          () => [
            isA<CheckoutLoadingState>(),
            isA<CheckoutReadyState>()
                .having(
                  (state) => state.paymentMethods,
                  'paymentMethods',
                  ['credit_card', 'paypal'],
                )
                .having(
                  (state) => state.selectedPaymentMethod,
                  'selectedPaymentMethod',
                  'credit_card',
                )
                .having((state) => state.totalAmount, 'totalAmount', 199.98),
          ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'emits failure when payment methods fail',
      build: () {
        final useCase = FakeOrderUseCase();
        useCase.paymentMethodsResult = const Failure(ApiError('Unauthorized'));
        return CheckoutBloc(orderUseCase: useCase);
      },
      act:
          (bloc) => bloc.add(
            const LoadCheckoutEvent(
              items: [item],
              shippingAddress: '123 Main St',
            ),
          ),
      expect:
          () => [
            isA<CheckoutLoadingState>(),
            isA<CheckoutFailureState>().having(
              (state) => state.errorMessage,
              'errorMessage',
              'Unauthorized',
            ),
          ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'updates selected payment method',
      build: () => CheckoutBloc(orderUseCase: FakeOrderUseCase()),
      seed:
          () => const CheckoutReadyState(
            items: [item],
            paymentMethods: ['credit_card', 'paypal'],
            selectedPaymentMethod: 'credit_card',
            shippingAddress: '123 Main St',
          ),
      act: (bloc) => bloc.add(const SelectPaymentMethodEvent('paypal')),
      expect:
          () => [
            isA<CheckoutReadyState>().having(
              (state) => state.selectedPaymentMethod,
              'selectedPaymentMethod',
              'paypal',
            ),
          ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'submits order and emits success',
      build: () => CheckoutBloc(orderUseCase: FakeOrderUseCase()),
      seed:
          () => const CheckoutReadyState(
            items: [item],
            paymentMethods: ['credit_card'],
            selectedPaymentMethod: 'credit_card',
            shippingAddress: '123 Main St',
          ),
      act: (bloc) => bloc.add(const SubmitOrderEvent()),
      expect:
          () => [
            isA<CheckoutReadyState>().having(
              (state) => state.isSubmitting,
              'isSubmitting',
              isTrue,
            ),
            isA<CheckoutSuccessState>().having(
              (state) => state.order.id,
              'order id',
              1,
            ),
          ],
    );

    blocTest<CheckoutBloc, CheckoutState>(
      'emits validation failure when shipping address is empty',
      build: () => CheckoutBloc(orderUseCase: FakeOrderUseCase()),
      seed:
          () => const CheckoutReadyState(
            items: [item],
            paymentMethods: ['credit_card'],
            selectedPaymentMethod: 'credit_card',
            shippingAddress: '',
          ),
      act: (bloc) => bloc.add(const SubmitOrderEvent()),
      expect:
          () => [
            isA<CheckoutFailureState>().having(
              (state) => state.errorMessage,
              'errorMessage',
              'Shipping address is required',
            ),
            isA<CheckoutReadyState>(),
          ],
    );
  });
}
