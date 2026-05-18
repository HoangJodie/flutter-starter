import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_grid.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_app_bar_icon.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_body.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_category_tabs.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_failure_view.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_search_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../../fixtures/test_data.dart';

class MockProductBloc extends Mock implements ProductBloc {
  ProductState _state;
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

  @override
  void add(ProductEvent event) {
    super.noSuchMethod(Invocation.method(#add, [event]));
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  const transparentPixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';
  const base64Image = 'data:image/png;base64,$transparentPixel';

  Widget buildWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  Widget buildWithBloc(Widget child, MockProductBloc bloc) {
    return MaterialApp(
      home: BlocProvider<ProductBloc>.value(
        value: bloc,
        child: Scaffold(body: child),
      ),
    );
  }

  group('ProductsAppBarIcon', () {
    testWidgets('renders icon button', (tester) async {
      await tester.pumpWidget(
        buildWidget(const ProductsAppBarIcon(iconData: Icons.shopping_cart)),
      );

      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);

      await tester.tap(find.byIcon(Icons.shopping_cart));
    });
  });

  group('ProductsSearchBar', () {
    testWidgets('renders hint and reports text changes', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final changes = <String>[];

      await tester.pumpWidget(
        buildWidget(
          ProductsSearchBar(controller: controller, onChanged: changes.add),
        ),
      );

      expect(find.text('Search products, brands...'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'watch');

      expect(controller.text, 'watch');
      expect(changes, contains('watch'));
    });
  });

  group('ProductsCategoryTabs', () {
    testWidgets('renders categories and reports selected index', (
      tester,
    ) async {
      final selected = <int>[];

      await tester.pumpWidget(
        buildWidget(
          ProductsCategoryTabs(
            categories: const ['All Items', 'Electronics', 'Fashion'],
            selectedIndex: 1,
            onSelected: selected.add,
          ),
        ),
      );

      expect(find.text('All Items'), findsOneWidget);
      expect(find.text('Electronics'), findsOneWidget);
      expect(find.text('Fashion'), findsOneWidget);

      await tester.tap(find.text('Fashion'));

      expect(selected, equals([2]));
    });
  });

  group('ProductsFailureView', () {
    testWidgets('renders error message and calls retry', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        buildWidget(
          ProductsFailureView(
            errorMessage: 'failed',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Error: failed'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      await tester.tap(find.text('Retry'));

      expect(retried, isTrue);
    });
  });

  group('ProductGrid', () {
    testWidgets('renders loading state', (tester) async {
      final bloc = MockProductBloc(initialState: ProductLoadingState());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        buildWithBloc(
          ProductGrid(
            onRetry: () {},
            onProductTap: (_) {},
            onAddToCart: (_) {},
            onFavoriteChanged: (_, __) {},
          ),
          bloc,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders empty state', (tester) async {
      final bloc = MockProductBloc(
        initialState: ProductSuccessState(products: const []),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(
        buildWithBloc(
          ProductGrid(
            onRetry: () {},
            onProductTap: (_) {},
            onAddToCart: (_) {},
            onFavoriteChanged: (_, __) {},
          ),
          bloc,
        ),
      );

      expect(find.text('No products found'), findsOneWidget);
    });

    testWidgets('renders products and calls product callbacks', (
      tester,
    ) async {
      final product = TestData.createTestProductEntity(image: base64Image);
      final bloc = MockProductBloc(
        initialState: ProductSuccessState(products: [product]),
      );
      addTearDown(bloc.close);
      ProductEntity? tappedProduct;
      ProductEntity? addedProduct;
      ProductEntity? favoriteProduct;
      bool? favoriteValue;

      await tester.pumpWidget(
        buildWithBloc(
          SizedBox(
            width: 520,
            height: 420,
            child: ProductGrid(
              onRetry: () {},
              onProductTap: (value) => tappedProduct = value,
              onAddToCart: (value) => addedProduct = value,
              onFavoriteChanged: (value, isFavorited) {
                favoriteProduct = value;
                favoriteValue = isFavorited;
              },
            ),
          ),
          bloc,
        ),
      );

      expect(find.text(product.name), findsOneWidget);

      await tester.tap(find.text(product.name));
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.byIcon(Icons.favorite_border));

      expect(tappedProduct, product);
      expect(addedProduct, product);
      expect(favoriteProduct, product);
      expect(favoriteValue, isTrue);
    });

    testWidgets('renders failure state and calls retry', (tester) async {
      final bloc = MockProductBloc(
        initialState: ProductFailureState(errorMessage: 'failed'),
      );
      addTearDown(bloc.close);
      var retried = false;

      await tester.pumpWidget(
        buildWithBloc(
          ProductGrid(
            onRetry: () => retried = true,
            onProductTap: (_) {},
            onAddToCart: (_) {},
            onFavoriteChanged: (_, __) {},
          ),
          bloc,
        ),
      );

      expect(find.text('Error: failed'), findsOneWidget);

      await tester.tap(find.text('Retry'));

      expect(retried, isTrue);
    });
  });

  group('ProductsBody', () {
    testWidgets('renders search, categories, and product grid', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final bloc = MockProductBloc(initialState: ProductInitialState());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        buildWithBloc(
          ProductsBody(
            searchController: controller,
            categories: const ['All Items', 'Electronics'],
            selectedCategoryIndex: 0,
            onSearchChanged: (_) {},
            onCategorySelected: (_) {},
            onRetry: () {},
            onProductTap: (_) {},
            onAddToCart: (_) {},
            onFavoriteChanged: (_, __) {},
          ),
          bloc,
        ),
      );

      expect(find.byType(ProductsSearchBar), findsOneWidget);
      expect(find.byType(ProductsCategoryTabs), findsOneWidget);
      expect(find.byType(ProductGrid), findsOneWidget);
    });
  });
}
