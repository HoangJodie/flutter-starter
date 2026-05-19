import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/auth/login_page.dart';
import 'package:flutter_demo/presentation/screens/checkout/checkout_page.dart';
import 'package:flutter_demo/presentation/screens/order_history/order_history_page.dart';
import 'package:flutter_demo/presentation/screens/products/products_page.dart';
import 'package:flutter_demo/presentation/screens/profile/profile_page.dart';
import 'package:flutter_demo/presentation/screens/test/test_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/test_data.dart';

void main() {
  group('AppRouter', () {
    test('routes map exposes expected page builders', () {
      expect(
        AppRouter.routes[AppRouter.initialRoute]!(FakeBuildContext()),
        isA<LoginPage>(),
      );
      expect(
        AppRouter.routes[AppRouter.productsRoute]!(FakeBuildContext()),
        isA<ProductsPage>(),
      );
      expect(
        AppRouter.routes[AppRouter.profileRoute]!(FakeBuildContext()),
        isA<ProfilePage>(),
      );
      expect(
        AppRouter.routes[AppRouter.orderHistoryRoute]!(FakeBuildContext()),
        isA<OrderHistoryPage>(),
      );
      expect(
        AppRouter.routes[AppRouter.testRoute]!(FakeBuildContext()),
        isA<TestPage>(),
      );
    });

    test('generateRoute returns material routes for known routes', () {
      expect(
        AppRouter.generateRoute(const RouteSettings(name: AppRouter.loginRoute)),
        isA<MaterialPageRoute>(),
      );
      expect(
        AppRouter.generateRoute(
          const RouteSettings(name: AppRouter.productsRoute),
        ),
        isA<MaterialPageRoute>(),
      );
      expect(
        AppRouter.generateRoute(
          const RouteSettings(name: AppRouter.profileRoute),
        ),
        isA<MaterialPageRoute>(),
      );
      expect(
        AppRouter.generateRoute(
          const RouteSettings(name: AppRouter.orderHistoryRoute),
        ),
        isA<MaterialPageRoute>(),
      );
      expect(
        AppRouter.generateRoute(
          const RouteSettings(
            name: AppRouter.productDetailRoute,
            arguments: 7,
          ),
        ),
        isA<MaterialPageRoute>(),
      );
      expect(
        AppRouter.generateRoute(
          RouteSettings(
            name: AppRouter.checkoutRoute,
            arguments: CheckoutPageArguments(
              product: TestData.createTestProductEntity(),
            ),
          ),
        ),
        isA<MaterialPageRoute>(),
      );
    });

    testWidgets('generateRoute builds fallback route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute:
              (_) => AppRouter.generateRoute(
                const RouteSettings(name: '/missing'),
              ),
        ),
      );

      expect(find.text('No route defined for /missing'), findsOneWidget);
    });

    testWidgets('generateRoute builds missing checkout arguments fallback', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute:
              (_) => AppRouter.generateRoute(
                const RouteSettings(name: AppRouter.checkoutRoute),
              ),
        ),
      );

      expect(find.text('Missing checkout arguments'), findsOneWidget);
    });
  });
}

class FakeBuildContext extends Fake implements BuildContext {}
