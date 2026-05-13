import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class AuthTabSelector extends StatelessWidget {
  final bool isLoginSelected;
  final ValueChanged<bool> onChanged;

  const AuthTabSelector({
    super.key,
    required this.isLoginSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 245, 245, 245),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(true),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: isLoginSelected ? AppColors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Login',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color:
                        isLoginSelected
                            ? AppColors.black
                            : const Color.fromARGB(126, 100, 100, 100),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(false),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color:
                      !isLoginSelected ? AppColors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Sign Up',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color:
                        !isLoginSelected
                            ? AppColors.black
                            : const Color.fromARGB(126, 100, 100, 100),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
