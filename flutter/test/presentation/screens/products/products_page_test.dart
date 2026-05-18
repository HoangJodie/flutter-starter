import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/products/products_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import '../../../fixtures/test_data.dart';

// -----------------------------------------------------------------------------
// MockProductBloc viết thủ công để tránh lỗi
// 'Null is not a subtype of ProductState' khi dùng MockBloc từ bloc_test
// -----------------------------------------------------------------------------
class MockProductBloc extends Mock implements ProductBloc {
  ProductState _state;
  final List<ProductEvent> addedEvents = [];
  final StreamController<ProductState> _controller =
      StreamController<ProductState>.broadcast();

  MockProductBloc({ProductState? initialState})
      : _state = initialState ?? ProductInitialState();

  @override
  ProductState get state => _state;

  @override
  Stream<ProductState> get stream => _controller.stream;

  @override
  bool get isClosed => false;

  void emitState(ProductState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  void add(ProductEvent event) {
    addedEvents.add(event);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  group('ProductsPage', () {
    late MockProductBloc mockBloc;

    setUp(() {
      mockBloc = MockProductBloc();
    });

    tearDown(() {
      mockBloc.close();
    });

    Widget buildWidget() {
      return MaterialApp(
        routes: {
          '/product-detail':
              (_) => const Scaffold(body: Text('Product Detail Route')),
          '/profile': (_) => const Scaffold(body: Text('Profile Route')),
        },
        home: ProductsPage(productBloc: mockBloc),
      );
    }

    // -------------------------------------------------------------------------
    // AppBar
    // -------------------------------------------------------------------------

    group('AppBar', () {
      testWidgets('should display "Discover" title', (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.text('Discover'), findsOneWidget);
      });

      testWidgets('should show notification and cart icons', (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byIcon(Icons.notifications_none), findsOneWidget);
        expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
      });
    });

    // -------------------------------------------------------------------------
    // Search bar
    // -------------------------------------------------------------------------

    group('Search bar', () {
      testWidgets('should render search bar with hint text', (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byType(TextField), findsOneWidget);
        expect(find.text('Search products, brands...'), findsOneWidget);
      });

      testWidgets('should dispatch FetchProductsEvent on text change',
          (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        await tester.enterText(find.byType(TextField), 'shirt');
        await tester.pump();

        expect(mockBloc.addedEvents.last, isA<FetchProductsEvent>());
        expect(
          (mockBloc.addedEvents.last as FetchProductsEvent).name,
          equals('shirt'),
        );
      });
    });

    // -------------------------------------------------------------------------
    // Category tabs
    // -------------------------------------------------------------------------

    group('Category tabs', () {
      testWidgets('should render all category tabs', (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.text('All Items'), findsOneWidget);
        expect(find.text('Electronics'), findsOneWidget);
        expect(find.text('Fashion'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
      });

      testWidgets('should dispatch FetchProductsEvent when category tapped',
          (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        await tester.tap(find.text('Electronics'));
        await tester.pump();

        expect(mockBloc.addedEvents.last, isA<FetchProductsEvent>());
      });
    });

    // -------------------------------------------------------------------------
    // ProductInitialState
    // -------------------------------------------------------------------------

    group('ProductInitialState', () {
      testWidgets('should render empty body without any product widgets',
          (tester) async {
        // initialState mặc định là ProductInitialState
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byType(GridView), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });
    });

    // -------------------------------------------------------------------------
    // ProductLoadingState
    // -------------------------------------------------------------------------

    group('ProductLoadingState', () {
      testWidgets('should show CircularProgressIndicator', (tester) async {
        mockBloc = MockProductBloc(initialState: ProductLoadingState());
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });

      testWidgets('should not show product grid while loading', (tester) async {
        mockBloc = MockProductBloc(initialState: ProductLoadingState());
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byType(GridView), findsNothing);
      });
    });

    // -------------------------------------------------------------------------
    // ProductSuccessState
    // -------------------------------------------------------------------------

    group('ProductSuccessState', () {
      testWidgets('should show product grid when products are returned',
          (tester) async {
        final products = [
          TestData.createTestProductEntity(),
          TestData.createTestProductEntity(id: 2, name: 'Product B'),
        ];
        mockBloc = MockProductBloc(
          initialState: ProductSuccessState(products: products),
        );
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.byType(GridView), findsOneWidget);
        expect(find.text(products[0].name), findsOneWidget);
        expect(find.text(products[1].name), findsOneWidget);
      });

      testWidgets('should show "No products found" when list is empty',
          (tester) async {
        mockBloc = MockProductBloc(
          initialState: ProductSuccessState(products: const []),
        );
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.text('No products found'), findsOneWidget);
        expect(find.byType(GridView), findsNothing);
      });

      testWidgets('should handle product tap, add to cart, and favorite', (
        tester,
      ) async {
        final product = TestData.createTestProductEntity(
          image:
              'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=',
        );
        mockBloc = MockProductBloc(
          initialState: ProductSuccessState(products: [product]),
        );

        await tester.pumpWidget(buildWidget());
        await tester.pump();

        await tester.ensureVisible(find.byIcon(Icons.add));
        await tester.tap(find.byIcon(Icons.add));
        await tester.pump();
        expect(find.text('${product.name} added to cart'), findsOneWidget);

        await tester.pump(const Duration(seconds: 4));
        await tester.ensureVisible(find.byIcon(Icons.favorite_border));
        await tester.tap(find.byIcon(Icons.favorite_border));
        await tester.pump();

        await tester.ensureVisible(find.text(product.name));
        await tester.tap(find.text(product.name));
        await tester.pumpAndSettle();
        expect(find.text('Product Detail Route'), findsOneWidget);
      });
    });

    // -------------------------------------------------------------------------
    // ProductFailureState
    // -------------------------------------------------------------------------

    group('ProductFailureState', () {
      const errorMessage = 'Something went wrong';

      testWidgets('should display error message', (tester) async {
        mockBloc = MockProductBloc(
          initialState: ProductFailureState(errorMessage: errorMessage),
        );
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.textContaining('Error: $errorMessage'), findsWidgets);
      });

      testWidgets('should show Retry button', (tester) async {
        mockBloc = MockProductBloc(
          initialState: ProductFailureState(errorMessage: errorMessage),
        );
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.text('Retry'), findsOneWidget);
      });

      testWidgets('should dispatch FetchProductsEvent when Retry tapped',
          (tester) async {
        mockBloc = MockProductBloc(
          initialState: ProductFailureState(errorMessage: errorMessage),
        );
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        await tester.tap(find.text('Retry'));
        await tester.pump();

        expect(mockBloc.addedEvents.last, isA<FetchProductsEvent>());
      });

      testWidgets('should show error snackbar via BlocListener', (
        tester,
      ) async {
        // Bắt đầu với InitialState, sau đó emit FailureState
        // để BlocListener có thể bắt được sự thay đổi state
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        mockBloc.emitState(ProductFailureState(errorMessage: errorMessage));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Error: $errorMessage'), findsWidgets);
      });
    });

    // -------------------------------------------------------------------------
    // Bottom navigation
    // -------------------------------------------------------------------------

    group('BottomNavBar', () {
      testWidgets('should render bottom navigation bar', (tester) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        expect(find.text('Shop'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
      });

      testWidgets('should navigate to profile when profile tab is tapped', (
        tester,
      ) async {
        await tester.pumpWidget(buildWidget());
        await tester.pump();

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(find.text('Profile Route'), findsOneWidget);
      });
    });
  });
}
