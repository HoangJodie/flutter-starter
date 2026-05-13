import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class AuthBiometricCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const AuthBiometricCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.cyan,
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Use biometrics for faster login',
            style: TextStyle(fontSize: 14, color: AppColors.textColor),
          ),
        ),
      ],
    );
  }
}
