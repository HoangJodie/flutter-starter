import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/checkout/checkout_order_item_tile.dart';

class CheckoutOrderSummaryCard extends StatelessWidget {
  final ProductEntity product;
  final int quantity;

  const CheckoutOrderSummaryCard({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGreyBorder),
      ),
      child: Column(
        children: [
          CheckoutOrderItemTile(product: product, quantity: quantity),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.lightGrey),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Standard Shipping',
                style: TextStyle(color: AppColors.paleSky, fontSize: 13),
              ),
              Text(
                'Free',
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
