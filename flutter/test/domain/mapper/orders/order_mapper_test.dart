import 'package:flutter_demo/data/services/models/order_response.dart';
import 'package:flutter_demo/domain/mapper/orders/order_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrderMapper', () {
    late OrderMapper mapper;

    setUp(() {
      mapper = OrderMapper();
    });

    test('maps order model to entity', () {
      const order = Order(
        id: 1,
        userId: 3,
        items: [
          OrderItem(productId: 10, quantity: 2, price: 99.99),
        ],
        totalAmount: 199.98,
        shippingAddress: '123 Main St',
        paymentMethod: 'paypal',
        status: 'pending',
      );

      final entity = mapper.mapToEntity(order);

      expect(entity.id, equals(1));
      expect(entity.userId, equals(3));
      expect(entity.items.length, equals(1));
      expect(entity.items.first.productId, equals(10));
      expect(entity.items.first.subtotal, equals(199.98));
      expect(entity.totalAmount, equals(199.98));
      expect(entity.shippingAddress, equals('123 Main St'));
      expect(entity.paymentMethod, equals('paypal'));
      expect(entity.status, equals('pending'));
    });

    test('maps null order to default entity', () {
      final entity = mapper.mapToEntity(null);

      expect(entity.id, equals(0));
      expect(entity.userId, equals(0));
      expect(entity.items, isEmpty);
      expect(entity.totalAmount, equals(0));
      expect(entity.shippingAddress, isEmpty);
      expect(entity.paymentMethod, isEmpty);
      expect(entity.status, isEmpty);
    });
  });
}
