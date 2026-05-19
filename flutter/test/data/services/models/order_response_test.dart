import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_demo/data/services/models/payment_methods_response.dart';
import 'package:flutter_demo/data/services/models/request/create_order_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PaymentMethodsResponse', () {
    test('parses successful payment methods response', () {
      final response = PaymentMethodsResponse.fromJson({
        'status': true,
        'data': ['credit_card', 'paypal'],
      });

      expect(response.status, isTrue);
      expect(response.data, equals(['credit_card', 'paypal']));
      expect(response.errorMessage, isNull);
    });

    test('parses error response', () {
      final response = PaymentMethodsResponse.fromJson({
        'status': false,
        'error': {'message': 'Unauthorized'},
      });

      expect(response.status, isFalse);
      expect(response.data, isEmpty);
      expect(response.errorMessage, contains('Unauthorized'));
    });
  });

  group('OrderResponse', () {
    test('parses successful order response', () {
      final response = OrderResponse.fromJson({
        'status': true,
        'data': {
          'id': 1,
          'userId': 3,
          'items': [
            {'productId': 10, 'quantity': 2, 'price': 99.99},
          ],
          'totalAmount': 199.98,
          'shippingAddress': '123 Main St',
          'paymentMethod': 'credit_card',
          'status': 'pending',
        },
      });

      expect(response.status, isTrue);
      expect(response.data?.id, equals(1));
      expect(response.data?.items.first.productId, equals(10));
      expect(response.data?.items.first.quantity, equals(2));
      expect(response.data?.items.first.price, equals(99.99));
      expect(response.data?.totalAmount, equals(199.98));
      expect(response.data?.shippingAddress, equals('123 Main St'));
      expect(response.data?.paymentMethod, equals('credit_card'));
      expect(response.data?.status, equals('pending'));
    });

    test('uses defaults when data is missing', () {
      final response = OrderResponse.fromJson({'status': true});

      expect(response.status, isTrue);
      expect(response.data, isNull);
    });
  });

  group('CreateOrderRequest', () {
    test('serializes request body expected by API', () {
      final request = CreateOrderRequest(
        items: const [
          CreateOrderItemRequest(productId: 1, quantity: 2, price: 99.99),
        ],
        totalAmount: 199.98,
        shippingAddress: '123 Main St',
        paymentMethod: 'credit_card',
      );

      expect(request.toJson(), {
        'items': [
          {'productId': 1, 'quantity': 2, 'price': 99.99},
        ],
        'totalAmount': 199.98,
        'shippingAddress': '123 Main St',
        'paymentMethod': 'credit_card',
      });
    });
  });
}
