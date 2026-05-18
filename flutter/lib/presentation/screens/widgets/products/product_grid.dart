import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_bloc.dart';
import 'package:flutter_demo/presentation/screens/products/bloc/product_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/product_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/products/products_failure_view.dart';

class ProductGrid extends StatelessWidget {
  final VoidCallback onRetry;
  final ValueChanged<ProductEntity> onProductTap;
  final ValueChanged<ProductEntity> onAddToCart;
  final void Function(ProductEntity product, bool isFavorited)
  onFavoriteChanged;

  const ProductGrid({
    super.key,
    required this.onRetry,
    required this.onProductTap,
    required this.onAddToCart,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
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
                onTap: () => onProductTap(product),
                onAddToCart: () => onAddToCart(product),
                onFavoriteChanged:
                    (isFavorited) => onFavoriteChanged(product, isFavorited),
              );
            },
          );
        }

        if (state is ProductFailureState) {
          return ProductsFailureView(
            errorMessage: state.errorMessage,
            onRetry: onRetry,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
