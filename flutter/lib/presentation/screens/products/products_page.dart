import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/repositories/product_repository.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/bottom_nav_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_app_bar_icon.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_body.dart';

class ProductsPage extends StatefulWidget {
  final ProductBloc? productBloc;

  const ProductsPage({super.key, this.productBloc});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  late final ProductBloc _productBloc;
  late final bool _ownsProductBloc;
  final List<String> categories = [
    'All Items',
    'Electronics',
    'Fashion',
    'Home',
  ];
  int selectedCategoryIndex = 0;
  int selectedNavIndex = 0;
  String? selectedPriceUnit;

  @override
  void initState() {
    super.initState();
    _ownsProductBloc = widget.productBloc == null;
    _productBloc =
        widget.productBloc ??
        (ProductBloc(
          productUseCase: ProductUseCase(
            repository: ProductRepository(
              productDataSource: ProductDataSource(),
              mapper: ProductMapper(),
            ),
          ),
        )..add(FetchProductsEvent(name: null, priceUnit: null)));
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsProductBloc) {
      _productBloc.close();
    }
    super.dispose();
  }

  void _fetchProducts(BuildContext context) {
    _productBloc.add(
      FetchProductsEvent(
        name: _searchController.text.isEmpty ? null : _searchController.text,
        priceUnit: selectedPriceUnit,
      ),
    );
  }

  void _onProductsListener(BuildContext context, ProductState state) {
    if (state is ProductLoadingState) {
      LoadingHelper.show();
      return;
    }

    if (LoadingHelper.isShow) {
      LoadingHelper.dismiss();
    }

    if (state is ProductFailureState) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${state.errorMessage}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        title: const Text(
          'Discover',
          style: TextStyle(
            color: AppColors.textColor,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          ProductsAppBarIcon(iconData: Icons.notifications_none),
          const SizedBox(width: 12),
          ProductsAppBarIcon(iconData: Icons.shopping_cart_outlined),
          const SizedBox(width: 12),
        ],
      ),
      body: BlocListener<ProductBloc, ProductState>(
        listener: _onProductsListener,
        child: ProductsBody(
          searchController: _searchController,
          categories: categories,
          selectedCategoryIndex: selectedCategoryIndex,
          onSearchChanged: (_) => _fetchProducts(context),
          onCategorySelected: (index) {
            setState(() {
              selectedCategoryIndex = index;
              selectedPriceUnit = null;
            });
            _fetchProducts(context);
          },
          onRetry: () => _fetchProducts(context),
          onProductTap: _openProductDetail,
          onAddToCart: _showProductAddedToCart,
          onFavoriteChanged: _showFavoriteChanged,
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: selectedNavIndex,
        onTap: (index) {
          setState(() {
            selectedNavIndex = index;
          });
          if (index == 3) {
            Navigator.of(context).pushNamed(AppRouter.profileRoute);
          }
        },
      ),
    );

    return BlocProvider<ProductBloc>.value(
      value: _productBloc,
      child: child,
    );
  }

  void _openProductDetail(ProductEntity product) {
    Navigator.of(
      context,
    ).pushNamed(AppRouter.productDetailRoute, arguments: product.id);
  }

  void _showProductAddedToCart(ProductEntity product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showFavoriteChanged(ProductEntity product, bool isFavorited) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorited
              ? '${product.name} added to favorites'
              : '${product.name} removed from favorites',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
