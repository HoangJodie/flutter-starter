import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/products/product.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class CheckoutOrderItemTile extends StatelessWidget {
  final ProductEntity product;
  final int quantity;

  const CheckoutOrderItemTile({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 72,
            height: 72,
            color: AppColors.lightGrey,
            child: _buildImage(product.image),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.paleSky, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Qty: $quantity',
          style: const TextStyle(color: AppColors.paleSky, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildImage(String image) {
    if (image.startsWith('data:image')) {
      try {
        final bytes = base64Decode(image.split(',').last);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (_) {
        return const Icon(Icons.image_not_supported, color: AppColors.paleSky);
      }
    }

    return CachedNetworkImage(
      imageUrl: image,
      fit: BoxFit.cover,
      placeholder:
          (_, __) => const Center(
            child: CircularProgressIndicator(color: AppColors.cyan),
          ),
      errorWidget:
          (_, __, ___) =>
              const Icon(Icons.image_not_supported, color: AppColors.paleSky),
    );
  }
}
