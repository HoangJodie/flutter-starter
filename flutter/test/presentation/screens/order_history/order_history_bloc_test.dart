import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_bloc.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_event.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_state.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderUseCase implements IOrderUseCase {
  Result<List<OrderEntity>, ApiError> ordersResult = const Success([
    OrderEntity(
      id: 1,
      userId: 3,
      items: [],
      totalAmount: 99,
      shippingAddress: '123 Main St',
      paymentMethod: 'credit_card',
      status: 'pending',
    ),
    OrderEntity(
      id: 2,
      userId: 3,
      items: [],
      totalAmount: 45,
      shippingAddress: '123 Main St',
      paymentMethod: 'paypal',
      status: 'delivered',
    ),
  ]);

  @override
  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<String>, ApiError>> getPaymentMethods() async {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<OrderEntity>, ApiError>> getOrders() async {
    return ordersResult;
  }
}

void main() {
  group('OrderHistoryBloc', () {
    blocTest<OrderHistoryBloc, OrderHistoryState>(
      'emits loading and loaded when orders load',
      build: () => OrderHistoryBloc(orderUseCase: FakeOrderUseCase()),
      act: (bloc) => bloc.add(const FetchOrderHistoryEvent()),
      expect:
          () => [
            isA<OrderHistoryLoadingState>(),
            isA<OrderHistoryLoadedState>().having(
              (state) => state.orders.length,
              'orders length',
              2,
            ),
          ],
    );

    blocTest<OrderHistoryBloc, OrderHistoryState>(
      'filters completed orders',
      build: () => OrderHistoryBloc(orderUseCase: FakeOrderUseCase()),
      seed:
          () => const OrderHistoryLoadedState(
            orders: [
              OrderEntity(
                id: 1,
                userId: 3,
                items: [],
                totalAmount: 99,
                shippingAddress: '123 Main St',
                paymentMethod: 'credit_card',
                status: 'pending',
              ),
              OrderEntity(
                id: 2,
                userId: 3,
                items: [],
                totalAmount: 45,
                shippingAddress: '123 Main St',
                paymentMethod: 'paypal',
                status: 'delivered',
              ),
            ],
          ),
      act:
          (bloc) => bloc.add(
            const ChangeOrderHistoryFilterEvent(OrderHistoryFilter.completed),
          ),
      expect:
          () => [
            isA<OrderHistoryLoadedState>()
                .having(
                  (state) => state.selectedFilter,
                  'selectedFilter',
                  OrderHistoryFilter.completed,
                )
                .having(
                  (state) => state.filteredOrders.length,
                  'filteredOrders length',
                  1,
                ),
          ],
    );

    blocTest<OrderHistoryBloc, OrderHistoryState>(
      'emits failure when orders fail',
      build: () {
        final useCase = FakeOrderUseCase();
        useCase.ordersResult = const Failure(ApiError('Unauthorized'));
        return OrderHistoryBloc(orderUseCase: useCase);
      },
      act: (bloc) => bloc.add(const FetchOrderHistoryEvent()),
      expect:
          () => [
            isA<OrderHistoryLoadingState>(),
            isA<OrderHistoryFailureState>().having(
              (state) => state.errorMessage,
              'errorMessage',
              'Unauthorized',
            ),
          ],
    );
  });
}
