import 'package:flutter/material.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_bloc.dart';
import 'package:flutter_demo/presentation/screens/checkout/checkout_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/test_data.dart';

class FakeOrderUseCase implements IOrderUseCase {
  Result<List<String>, ApiError> paymentMethodsResult =
      const Success(['credit_card', 'paypal']);
  Result<OrderEntity, ApiError> createOrderResult = const Success(
    OrderEntity(
      id: 7,
      userId: 3,
      items: [],
      totalAmount: 99.99,
      shippingAddress: '123 Main St',
      paymentMethod: 'credit_card',
      status: 'pending',
    ),
  );
  CreateOrderRequest? capturedRequest;

  @override
  Future<Result<List<String>, ApiError>> getPaymentMethods() async {
    return paymentMethodsResult;
  }

  @override
  Future<Result<List<OrderEntity>, ApiError>> getOrders() async {
    return const Success([]);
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
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  const base64Image = 'data:image/png;base64,$transparentPixel';

  Widget buildPage(FakeOrderUseCase useCase) {
    return MaterialApp(
      home: CheckoutPage(
        arguments: CheckoutPageArguments(
          product: TestData.createTestProductEntity(image: base64Image),
          quantity: 2,
          shippingAddress: '123 Main St',
        ),
        checkoutBloc: CheckoutBloc(orderUseCase: useCase),
      ),
    );
  }

  group('CheckoutPage', () {
    testWidgets('loads checkout content from use case', (tester) async {
      await tester.pumpWidget(buildPage(FakeOrderUseCase()));
      await tester.pump();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Order Summary'), findsOneWidget);
      expect(find.text('Shipping Address'), findsOneWidget);
      expect(find.text('Payment Method'), findsOneWidget);
      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('Paypal'), findsOneWidget);
      expect(find.text('\$199.98'), findsOneWidget);
    });

    testWidgets('edits shipping address', (tester) async {
      await tester.pumpWidget(buildPage(FakeOrderUseCase()));
      await tester.pump();

      await tester.tap(find.text('Edit'));
      await tester.pump();

      await tester.enterText(find.byType(TextField), '456 New Address');
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('456 New Address'), findsOneWidget);
    });

    testWidgets('submits order and renders success state', (tester) async {
      final useCase = FakeOrderUseCase();

      await tester.pumpWidget(buildPage(useCase));
      await tester.pump();

      await tester.tap(find.text('Confirm Purchase'));
      await tester.pump();
      await tester.pump();

      expect(useCase.capturedRequest?.totalAmount, equals(199.98));
      expect(useCase.capturedRequest?.shippingAddress, equals('123 Main St'));
      expect(useCase.capturedRequest?.paymentMethod, equals('credit_card'));
      expect(find.text('Order #7 created'), findsWidgets);
    });

    testWidgets('renders failure state when payment methods fail', (
      tester,
    ) async {
      final useCase = FakeOrderUseCase()
        ..paymentMethodsResult = const Failure(ApiError('Unauthorized'));

      await tester.pumpWidget(buildPage(useCase));
      await tester.pump();

      expect(find.text('Unauthorized'), findsWidgets);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
