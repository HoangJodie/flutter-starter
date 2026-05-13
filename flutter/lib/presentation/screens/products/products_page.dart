import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/data/data_sources/product_datasource.dart';
import 'package:flutter_demo/data/repositories/product_repository.dart';
import 'package:flutter_demo/domain/mapper/products/product_mapper.dart';
import 'package:flutter_demo/domain/usecases/product_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_event.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/bottom_nav_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_card.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchProducts(BuildContext context) {
    context.read<ProductBloc>().add(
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
    return BlocProvider<ProductBloc>(
      create:
          (context) => ProductBloc(
            productUseCase: ProductUseCase(
              repository: ProductRepository(
                productDataSource: ProductDataSource(),
                mapper: ProductMapper(),
              ),
            ),
          )..add(FetchProductsEvent(name: null, priceUnit: null)),
      child: Scaffold(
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
            _buildAppBarIcon(Icons.notifications_none),
            const SizedBox(width: 12),
            _buildAppBarIcon(Icons.shopping_cart_outlined),
            const SizedBox(width: 12),
          ],
        ),
        body: BlocListener<ProductBloc, ProductState>(
          listener: _onProductsListener,
          child: _buildBody(),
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
      ),
    );
  }

  Widget _buildAppBarIcon(IconData iconData) {
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        icon: Icon(iconData, color: AppColors.textColor),
        onPressed: () {},
      ),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildSearchBar(),
              const SizedBox(height: 22),
              _buildCategoryTabs(),
              const SizedBox(height: 22),
              _buildProductsGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Builder(
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _fetchProducts(context),
              decoration: InputDecoration(
                hintText: 'Search products, brands...',
                hintStyle: const TextStyle(color: AppColors.paleSky),
                prefixIcon: const Icon(Icons.search, color: AppColors.paleSky),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 16,
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = selectedCategoryIndex == index;
          return Padding(
            padding: EdgeInsets.only(
              right: index == categories.length - 1 ? 0 : 10,
            ),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategoryIndex = index;
                  selectedPriceUnit = null;
                });
                _fetchProducts(context);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.cyan : AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.white : AppColors.textColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductsGrid() {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductInitialState) {
          return const SizedBox.shrink();
        }

        if (state is ProductLoadingState) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.cyan),
              ),
            ),
          );
        }

        if (state is ProductSuccessState) {
          if (state.products.isEmpty) {
            return const SizedBox(
              height: 200,
              child: Center(child: Text('No products found')),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: state.products.length,
            itemBuilder: (context, index) {
              final product = state.products[index];
              return ProductCard(
                product: product,
                onAddToCart: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                onFavoriteChanged: (isFavorited) {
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
                },
              );
            },
          );
        }

        if (state is ProductFailureState) {
          return SizedBox(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.red,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Error: ${state.errorMessage}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textColor),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _fetchProducts(context),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
