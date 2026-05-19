import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/presentation/screens/checkout/bloc/checkout_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CheckoutEvent', () {
    test('props include event payloads', () {
      const item = OrderItemEntity(productId: 1, quantity: 2, price: 10);

      expect(
        const LoadCheckoutEvent(
          items: [item],
          shippingAddress: '123 Main St',
        ).props,
        [
          [item],
          '123 Main St',
        ],
      );
      expect(const SelectPaymentMethodEvent('paypal').props, ['paypal']);
      expect(const UpdateShippingAddressEvent('456 Main St').props, [
        '456 Main St',
      ]);
      expect(const SubmitOrderEvent().props, isEmpty);
    });
  });
}
