import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class PageHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final Color backgroundColor;

  const PageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
    this.backgroundColor = AppColors.white,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 0,
      centerTitle: true,
      leading:
          onBack != null
              ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textColor),
                onPressed: onBack,
              )
              : null,
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textColor,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      actions: actions,
    );
  }
}
