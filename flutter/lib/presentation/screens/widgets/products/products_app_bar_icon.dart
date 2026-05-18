import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class ProductsAppBarIcon extends StatelessWidget {
  final IconData iconData;

  const ProductsAppBarIcon({super.key, required this.iconData});

  @override
  Widget build(BuildContext context) {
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
}
