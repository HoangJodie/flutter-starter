import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/order_datasource.dart';
import 'package:flutter_demo/data/repositories/order_repository.dart';
import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_demo/data/services/models/payment_methods_response.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/mapper/orders/order_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderDataSource implements IOrderDataSource {
  PaymentMethodsResponse paymentMethodsResponse =
      const PaymentMethodsResponse(status: true, data: ['credit_card']);
  OrderResponse orderResponse = const OrderResponse(
    status: true,
    data: Order(
      id: 1,
      userId: 3,
      items: [OrderItem(productId: 1, quantity: 2, price: 99.99)],
      totalAmount: 199.98,
      shippingAddress: '123 Main St',
      paymentMethod: 'credit_card',
      status: 'pending',
    ),
  );
  Object? paymentMethodsException;
  Object? createOrderException;
  CreateOrderRequest? capturedRequest;

  @override
  Future<PaymentMethodsResponse> getPaymentMethods() async {
    final exception = paymentMethodsException;
    if (exception != null) throw exception;
    return paymentMethodsResponse;
  }

  @override
  Future<OrderResponse> createOrder(CreateOrderRequest request) async {
    capturedRequest = request;
    final exception = createOrderException;
    if (exception != null) throw exception;
    return orderResponse;
  }
}

void main() {
  group('OrderRepository', () {
    late FakeOrderDataSource dataSource;
    late OrderRepository repository;

    setUp(() {
      dataSource = FakeOrderDataSource();
      repository = OrderRepository(
        orderDataSource: dataSource,
        mapper: OrderMapper(),
      );
    });

    test('returns payment methods on success', () async {
      dataSource.paymentMethodsResponse = const PaymentMethodsResponse(
        status: true,
        data: ['credit_card', 'paypal'],
      );

      final result = await repository.getPaymentMethods();

      expect(result, isA<Success<List<String>, ApiError>>());
      expect((result as Success<List<String>, ApiError>).value, [
        'credit_card',
        'paypal',
      ]);
    });

    test('returns failure when payment methods response is unsuccessful', () async {
      dataSource.paymentMethodsResponse = const PaymentMethodsResponse(
        status: false,
        data: [],
        errorMessage: 'Unauthorized',
      );

      final result = await repository.getPaymentMethods();

      expect(result, isA<Failure<List<String>, ApiError>>());
      expect(
        (result as Failure<List<String>, ApiError>).exception.errorCode,
        equals('Unauthorized'),
      );
    });

    test('returns created order on success', () async {
      final request = CreateOrderRequest(
        items: const [
          CreateOrderItemRequest(productId: 1, quantity: 2, price: 99.99),
        ],
        totalAmount: 199.98,
        shippingAddress: '123 Main St',
        paymentMethod: 'credit_card',
      );

      final result = await repository.createOrder(request);

      expect(result, isA<Success>());
      expect((result as Success).value.id, equals(1));
      expect(dataSource.capturedRequest, same(request));
    });

    test('returns failure when create order response has no data', () async {
      dataSource.orderResponse = const OrderResponse(
        status: true,
        data: null,
      );

      final result = await repository.createOrder(
        CreateOrderRequest(
          items: const [],
          totalAmount: 0,
          shippingAddress: '',
          paymentMethod: '',
        ),
      );

      expect(result, isA<Failure>());
    });

    test('returns failure when data source throws', () async {
      dataSource.createOrderException = Exception('Network error');

      final result = await repository.createOrder(
        CreateOrderRequest(
          items: const [],
          totalAmount: 0,
          shippingAddress: '',
          paymentMethod: '',
        ),
      );

      expect(result, isA<Failure>());
    });
  });
}
