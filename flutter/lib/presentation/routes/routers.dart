import 'package:flutter_demo/presentation/screens/auth/login_page.dart';
import 'package:flutter_demo/presentation/screens/checkout/checkout_page.dart';
import 'package:flutter_demo/presentation/screens/order_history/order_history_page.dart';
import 'package:flutter_demo/presentation/screens/products/product_detail_page.dart';
import 'package:flutter_demo/presentation/screens/products/products_page.dart';
import 'package:flutter_demo/presentation/screens/profile/profile_page.dart';
import 'package:flutter_demo/presentation/screens/test/test_page.dart';
import 'package:flutter/material.dart';

abstract class AppRouter {
  static const String initialRoute = '/';
  static const String loginRoute = '/login';
  static const String plashRoute = '/plash';
  static const String dashboardRoute = '/dashboard';
  static const String productsRoute = '/products';
  static const String productDetailRoute = '/product-detail';
  static const String checkoutRoute = '/checkout';
  static const String orderHistoryRoute = '/order-history';
  static const String profileRoute = '/profile';
  static const String testRoute = '/test';

  static final RouteObserver<ModalRoute> routeObserver =
      RouteObserver<ModalRoute>();
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Map<String, Widget Function(BuildContext)> routes = {
    initialRoute: (context) => const LoginPage(),
    productsRoute: (context) => const ProductsPage(),
    orderHistoryRoute: (context) => const OrderHistoryPage(),
    profileRoute: (context) => const ProfilePage(),
    testRoute: (context) => const TestPage(),
  };

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouter.loginRoute:
        // var arg = settings.arguments as NotificationArguments?;
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return LoginPage();
          },
        );
      case AppRouter.productsRoute:
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return const ProductsPage();
          },
        );
      case AppRouter.productDetailRoute:
        final productId = settings.arguments as int? ?? 0;
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return ProductDetailPage(productId: productId);
          },
        );
      case AppRouter.checkoutRoute:
        final arguments = settings.arguments as CheckoutPageArguments?;
        if (arguments == null) {
          return MaterialPageRoute(
            builder:
                (_) => const Scaffold(
                  body: Center(child: Text('Missing checkout arguments')),
                ),
          );
        }
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return CheckoutPage(arguments: arguments);
          },
        );
      case AppRouter.orderHistoryRoute:
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return const OrderHistoryPage();
          },
        );
      case AppRouter.profileRoute:
        return MaterialPageRoute<dynamic>(
          builder: (context) {
            return const ProfilePage();
          },
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
        );
    }
  }
}
