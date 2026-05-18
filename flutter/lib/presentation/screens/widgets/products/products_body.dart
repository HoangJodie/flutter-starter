import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_grid.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_category_tabs.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_search_bar.dart';

class ProductsBody extends StatelessWidget {
  final TextEditingController searchController;
  final List<String> categories;
  final int selectedCategoryIndex;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int> onCategorySelected;
  final VoidCallback onRetry;
  final ValueChanged<ProductEntity> onProductTap;
  final ValueChanged<ProductEntity> onAddToCart;
  final void Function(ProductEntity product, bool isFavorited)
  onFavoriteChanged;

  const ProductsBody({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategoryIndex,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required this.onRetry,
    required this.onProductTap,
    required this.onAddToCart,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              ProductsSearchBar(
                controller: searchController,
                onChanged: onSearchChanged,
              ),
              const SizedBox(height: 22),
              ProductsCategoryTabs(
                categories: categories,
                selectedIndex: selectedCategoryIndex,
                onSelected: onCategorySelected,
              ),
              const SizedBox(height: 22),
              ProductGrid(
                onRetry: onRetry,
                onProductTap: onProductTap,
                onAddToCart: onAddToCart,
                onFavoriteChanged: onFavoriteChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
