import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class ProductDetailImage extends StatelessWidget {
  final String imageSource;

  const ProductDetailImage({super.key, required this.imageSource});

  @override
  Widget build(BuildContext context) {
    final isBase64 = imageSource.startsWith('data:image');

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child:
          isBase64
              ? Image.memory(
                base64Decode(imageSource.split(',').last),
                height: 360,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, _) => const _ImageError(),
              )
              : CachedNetworkImage(
                imageUrl: imageSource,
                height: 360,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) => const SizedBox(
                      height: 360,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.cyan),
                      ),
                    ),
                errorWidget: (context, url, error) => const _ImageError(),
              ),
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 360,
      color: AppColors.lightGrey,
      child: const Center(
        child: Icon(
          Icons.image_not_supported,
          size: 52,
          color: AppColors.paleSky,
        ),
      ),
    );
  }
}
