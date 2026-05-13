import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class AuthContinueDivider extends StatelessWidget {
  const AuthContinueDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: Divider(thickness: 1, color: AppColors.lightGrey)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Or continue with',
            style: TextStyle(color: AppColors.textLightGrey, fontSize: 13),
          ),
        ),
        Expanded(child: Divider(thickness: 1, color: AppColors.lightGrey)),
      ],
    );
  }
}
