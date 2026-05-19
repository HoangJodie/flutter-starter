import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_event.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const orders = [
    OrderEntity(
      id: 1,
      userId: 1,
      items: [],
      totalAmount: 10,
      shippingAddress: '',
      paymentMethod: '',
      status: 'pending',
    ),
    OrderEntity(
      id: 2,
      userId: 1,
      items: [],
      totalAmount: 20,
      shippingAddress: '',
      paymentMethod: '',
      status: 'processing',
    ),
    OrderEntity(
      id: 3,
      userId: 1,
      items: [],
      totalAmount: 30,
      shippingAddress: '',
      paymentMethod: '',
      status: 'completed',
    ),
    OrderEntity(
      id: 4,
      userId: 1,
      items: [],
      totalAmount: 40,
      shippingAddress: '',
      paymentMethod: '',
      status: 'canceled',
    ),
  ];

  group('OrderHistory events and states', () {
    test('event props are stable', () {
      expect(const FetchOrderHistoryEvent().props, isEmpty);
      expect(const RefreshOrderHistoryEvent().props, isEmpty);
      expect(
        const ChangeOrderHistoryFilterEvent(OrderHistoryFilter.cancelled).props,
        [OrderHistoryFilter.cancelled],
      );
    });

    test('filters orders by status groups', () {
      expect(
        const OrderHistoryLoadedState(orders: orders).filteredOrders.length,
        4,
      );
      expect(
        const OrderHistoryLoadedState(
          orders: orders,
          selectedFilter: OrderHistoryFilter.ongoing,
        ).filteredOrders.map((order) => order.id),
        [1, 2],
      );
      expect(
        const OrderHistoryLoadedState(
          orders: orders,
          selectedFilter: OrderHistoryFilter.completed,
        ).filteredOrders.single.id,
        3,
      );
      expect(
        const OrderHistoryLoadedState(
          orders: orders,
          selectedFilter: OrderHistoryFilter.cancelled,
        ).filteredOrders.single.id,
        4,
      );
    });

    test('copyWith and props keep values when omitted', () {
      const state = OrderHistoryLoadedState(
        orders: orders,
        selectedFilter: OrderHistoryFilter.completed,
      );

      final copied = state.copyWith();
      final changed = state.copyWith(selectedFilter: OrderHistoryFilter.all);

      expect(copied.orders, orders);
      expect(copied.selectedFilter, OrderHistoryFilter.completed);
      expect(changed.selectedFilter, OrderHistoryFilter.all);
      expect(const OrderHistoryInitialState().props, isEmpty);
      expect(const OrderHistoryLoadingState().props, isEmpty);
      expect(const OrderHistoryFailureState('error').props, ['error']);
    });
  });
}
