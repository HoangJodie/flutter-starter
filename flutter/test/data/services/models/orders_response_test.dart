import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrdersResponse', () {
    test('parses list of orders', () {
      final response = OrdersResponse.fromJson({
        'status': true,
        'data': [
          {
            'id': 1,
            'userId': 3,
            'items': [
              {'productId': 1, 'quantity': 2, 'price': 99.99},
            ],
            'totalAmount': 199.98,
            'shippingAddress': '123 Main St',
            'paymentMethod': 'credit_card',
            'status': 'pending',
          },
        ],
      });

      expect(response.status, isTrue);
      expect(response.data.length, 1);
      expect(response.data.first.id, 1);
      expect(response.data.first.items.first.quantity, 2);
    });

    test('uses defaults when list payload is missing', () {
      final response = OrdersResponse.fromJson({'status': true});

      expect(response.status, isTrue);
      expect(response.data, isEmpty);
      expect(response.errorMessage, isNull);
    });

    test('parses error message from error object', () {
      final response = OrdersResponse.fromJson({
        'status': false,
        'data': [],
        'error': {'message': 'Unauthorized'},
      });

      expect(response.status, isFalse);
      expect(response.data, isEmpty);
      expect(response.errorMessage, contains('Unauthorized'));
    });
  });
}
