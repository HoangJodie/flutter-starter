import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_empty_view.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_filter_tabs.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_status_badge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('OrderHistory widgets', () {
    testWidgets('renders order card with API-backed fields', (tester) async {
      const order = OrderEntity(
        id: 12,
        userId: 3,
        items: [OrderItemEntity(productId: 5, quantity: 2, price: 20)],
        totalAmount: 40,
        shippingAddress: '123 Main St',
        paymentMethod: 'credit_card',
        status: 'pending',
      );

      await tester.pumpWidget(wrap(const OrderHistoryCard(order: order)));

      expect(find.text('ORDER #ORD-00012'), findsOneWidget);
      expect(find.text('\$40.00'), findsOneWidget);
      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('123 Main St'), findsOneWidget);
      expect(find.text('Product #5 x2'), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);
    });

    testWidgets('renders fallback texts for missing optional fields', (
      tester,
    ) async {
      const order = OrderEntity(
        id: 1,
        userId: 3,
        items: [],
        totalAmount: 0,
        shippingAddress: '',
        paymentMethod: '',
        status: '',
      );

      await tester.pumpWidget(wrap(const OrderHistoryCard(order: order)));

      expect(find.text('No payment method'), findsOneWidget);
      expect(find.text('No shipping address'), findsOneWidget);
      expect(find.text('No items'), findsOneWidget);
      expect(find.text('UNKNOWN'), findsOneWidget);
    });

    testWidgets('filter tabs reports selected filter', (tester) async {
      OrderHistoryFilter? selected;

      await tester.pumpWidget(
        wrap(
          OrderHistoryFilterTabs(
            selectedFilter: OrderHistoryFilter.all,
            onFilterSelected: (filter) => selected = filter,
          ),
        ),
      );

      await tester.tap(find.text('Completed'));
      await tester.pump();

      expect(selected, OrderHistoryFilter.completed);
    });

    testWidgets('status badge supports known status groups', (tester) async {
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              OrderStatusBadge(status: 'delivered'),
              OrderStatusBadge(status: 'shipped'),
              OrderStatusBadge(status: 'cancelled'),
            ],
          ),
        ),
      );

      expect(find.text('DELIVERED'), findsOneWidget);
      expect(find.text('SHIPPED'), findsOneWidget);
      expect(find.text('CANCELLED'), findsOneWidget);
    });

    testWidgets('empty view renders default copy', (tester) async {
      await tester.pumpWidget(wrap(const OrderHistoryEmptyView()));

      expect(find.text('No orders yet'), findsOneWidget);
      expect(
        find.text('Your orders will appear here after checkout.'),
        findsOneWidget,
      );
    });
  });
}
