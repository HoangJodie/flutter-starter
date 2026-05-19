import 'package:flutter/material.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_bloc.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_event.dart';
import 'package:flutter_demo/presentation/screens/order_history/order_history_page.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderUseCase implements IOrderUseCase {
  int getOrdersCallCount = 0;
  Result<List<OrderEntity>, ApiError> ordersResult = const Success([
    OrderEntity(
      id: 1,
      userId: 3,
      items: [],
      totalAmount: 25,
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
    getOrdersCallCount++;
    return ordersResult;
  }
}

void main() {
  Widget buildPage(OrderHistoryBloc bloc) {
    return MaterialApp(
      home: OrderHistoryPage(orderHistoryBloc: bloc),
    );
  }

  group('OrderHistoryPage', () {
    testWidgets('renders loaded orders', (tester) async {
      final useCase = FakeOrderUseCase();
      final bloc = OrderHistoryBloc(orderUseCase: useCase);

      await tester.pumpWidget(buildPage(bloc));
      bloc.add(const FetchOrderHistoryEvent());
      await tester.pump();
      await tester.pump();

      expect(find.text('Order History'), findsOneWidget);
      expect(find.text('ORDER #ORD-00001'), findsOneWidget);
      expect(find.text('DELIVERED'), findsOneWidget);
    });

    testWidgets('renders empty filtered state and changes filter', (
      tester,
    ) async {
      final useCase = FakeOrderUseCase();
      final bloc = OrderHistoryBloc(orderUseCase: useCase);

      await tester.pumpWidget(buildPage(bloc));
      bloc.add(const FetchOrderHistoryEvent());
      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Cancelled'));
      await tester.pump();

      expect(find.text('No matching orders'), findsOneWidget);
      expect(
        find.text('Orders matching this status will appear here.'),
        findsOneWidget,
      );
    });

    testWidgets('search and back actions are tappable', (tester) async {
      final useCase = FakeOrderUseCase();
      final bloc = OrderHistoryBloc(orderUseCase: useCase);

      await tester.pumpWidget(buildPage(bloc));

      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      expect(find.text('Order History'), findsOneWidget);
    });

    testWidgets('renders failure and retry', (tester) async {
      final useCase = FakeOrderUseCase()
        ..ordersResult = const Failure(ApiError('Unauthorized'));
      final bloc = OrderHistoryBloc(orderUseCase: useCase);

      await tester.pumpWidget(buildPage(bloc));
      bloc.add(const FetchOrderHistoryEvent());
      await tester.pump();
      await tester.pump();

      expect(find.text('Unauthorized'), findsWidgets);
      expect(find.text('Retry'), findsOneWidget);

      useCase.ordersResult = const Success([]);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.text('No matching orders'), findsOneWidget);
      expect(useCase.getOrdersCallCount, greaterThanOrEqualTo(2));
    });
  });
}
