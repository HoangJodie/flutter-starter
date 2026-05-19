import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_order_item_tile.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_order_summary_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_payment_method_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_section_header.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_shipping_address_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_total_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/test_data.dart';

void main() {
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  const base64Image = 'data:image/png;base64,$transparentPixel';

  Widget buildWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('CheckoutSectionHeader', () {
    testWidgets('renders title and calls action', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        buildWidget(
          CheckoutSectionHeader(
            title: 'Shipping Address',
            actionText: 'Edit',
            onActionTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Shipping Address'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);

      await tester.tap(find.text('Edit'));
      expect(tapped, isTrue);
    });

    testWidgets('hides action when actionText is null', (tester) async {
      await tester.pumpWidget(
        buildWidget(const CheckoutSectionHeader(title: 'Order Summary')),
      );

      expect(find.text('Order Summary'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('CheckoutOrderItemTile', () {
    testWidgets('renders product details and quantity', (tester) async {
      final product = TestData.createTestProductEntity(image: base64Image);

      await tester.pumpWidget(
        buildWidget(CheckoutOrderItemTile(product: product, quantity: 2)),
      );

      expect(find.text(product.name), findsOneWidget);
      expect(find.text(product.description), findsOneWidget);
      expect(find.text('\$99.99'), findsOneWidget);
      expect(find.text('Qty: 2'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('CheckoutOrderSummaryCard', () {
    testWidgets('renders item and shipping row', (tester) async {
      final product = TestData.createTestProductEntity(image: base64Image);

      await tester.pumpWidget(
        buildWidget(CheckoutOrderSummaryCard(product: product, quantity: 1)),
      );

      expect(find.text(product.name), findsOneWidget);
      expect(find.text('Standard Shipping'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
    });
  });

  group('CheckoutShippingAddressCard', () {
    testWidgets('renders selected address with check icon', (tester) async {
      await tester.pumpWidget(
        buildWidget(
          const CheckoutShippingAddressCard(
            title: 'Home',
            address: '123 Main St',
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('123 Main St'), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('hides check icon when not selected', (tester) async {
      await tester.pumpWidget(
        buildWidget(
          const CheckoutShippingAddressCard(
            title: 'Office',
            address: '456 Office St',
            selected: false,
          ),
        ),
      );

      expect(find.text('Office'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
    });
  });

  group('CheckoutPaymentMethodCard', () {
    testWidgets('renders selected card and calls tap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        buildWidget(
          CheckoutPaymentMethodCard(
            paymentMethod: 'credit_card',
            selected: true,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('credit_card'), findsOneWidget);
      expect(find.byIcon(Icons.credit_card), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);

      await tester.tap(find.byType(CheckoutPaymentMethodCard));
      expect(tapped, isTrue);
    });

    testWidgets('uses wallet and cash icons for matching methods', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget(
          Column(
            children: [
              CheckoutPaymentMethodCard(
                paymentMethod: 'paypal',
                selected: false,
                onTap: () {},
              ),
              CheckoutPaymentMethodCard(
                paymentMethod: 'cash_on_delivery',
                selected: false,
                onTap: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.account_balance_wallet_outlined), findsOneWidget);
      expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_off), findsNWidgets(2));
    });
  });

  group('CheckoutTotalBar', () {
    testWidgets('renders total and calls confirm', (tester) async {
      var confirmed = false;

      await tester.pumpWidget(
        buildWidget(
          CheckoutTotalBar(
            totalAmount: 199.98,
            isSubmitting: false,
            onConfirm: () => confirmed = true,
          ),
        ),
      );

      expect(find.text('Total Amount'), findsOneWidget);
      expect(find.text('\$199.98'), findsOneWidget);
      expect(find.text('Confirm Purchase'), findsOneWidget);
      expect(find.text('Secure SSL Encrypted Checkout'), findsOneWidget);

      await tester.tap(find.text('Confirm Purchase'));
      expect(confirmed, isTrue);
    });

    testWidgets('disables button and shows progress while submitting', (
      tester,
    ) async {
      var confirmed = false;

      await tester.pumpWidget(
        buildWidget(
          CheckoutTotalBar(
            totalAmount: 199.98,
            isSubmitting: true,
            onConfirm: () => confirmed = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Confirm Purchase'), findsNothing);
      expect(confirmed, isFalse);
    });
  });
}
