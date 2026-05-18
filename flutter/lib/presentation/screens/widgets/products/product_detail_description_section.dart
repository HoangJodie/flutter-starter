import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class ProductDetailDescriptionSection extends StatefulWidget {
  final String description;

  const ProductDetailDescriptionSection({super.key, required this.description});

  @override
  State<ProductDetailDescriptionSection> createState() =>
      _ProductDetailDescriptionSectionState();
}

class _ProductDetailDescriptionSectionState
    extends State<ProductDetailDescriptionSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final description = widget.description;
    final displayText =
        _isExpanded || description.length < 120
            ? description
            : '${description.substring(0, 120).trim()}...';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 15,
            right: 15,
            top: 15,
            bottom: 5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Product Description',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                displayText,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.paleSky,
                  height: 1.6,
                ),
              ),
              if (description.length >= 120)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Text(
                    _isExpanded ? 'Show less' : 'Read more...',
                    style: const TextStyle(
                      color: AppColors.cyan,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
