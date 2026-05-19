import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/domain/repositories/order_repository_interface.dart';
import 'package:flutter_demo/domain/usecases/order_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrderRepository implements IOrderRepository {
  Result<List<String>, ApiError> paymentMethodsResult =
      const Success(['credit_card']);
  Result<OrderEntity, ApiError> createOrderResult = const Success(
    OrderEntity(
      id: 1,
      userId: 3,
      items: [],
      totalAmount: 0,
      shippingAddress: '',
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
  Future<Result<OrderEntity, ApiError>> createOrder(
    CreateOrderRequest request,
  ) async {
    capturedRequest = request;
    return createOrderResult;
  }
}

void main() {
  group('OrderUseCase', () {
    late FakeOrderRepository repository;
    late OrderUseCase useCase;

    setUp(() {
      repository = FakeOrderRepository();
      useCase = OrderUseCase(repository: repository);
    });

    test('returns payment methods from repository', () async {
      repository.paymentMethodsResult = const Success(['paypal']);

      final result = await useCase.getPaymentMethods();

      expect(result, isA<Success<List<String>, ApiError>>());
      expect((result as Success<List<String>, ApiError>).value, ['paypal']);
    });

    test('passes create order request to repository', () async {
      final request = CreateOrderRequest(
        items: const [
          CreateOrderItemRequest(productId: 1, quantity: 1, price: 10),
        ],
        totalAmount: 10,
        shippingAddress: '123 Main St',
        paymentMethod: 'paypal',
      );

      final result = await useCase.createOrder(request);

      expect(result, isA<Success<OrderEntity, ApiError>>());
      expect(repository.capturedRequest, same(request));
    });

    test('returns failure from repository', () async {
      repository.paymentMethodsResult = const Failure(ApiError('error'));

      final result = await useCase.getPaymentMethods();

      expect(result, isA<Failure<List<String>, ApiError>>());
    });
  });
}
