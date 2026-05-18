import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class ProfileFailureView extends StatelessWidget {
  final VoidCallback onRetry;

  const ProfileFailureView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        const Center(
          child: Text(
            'Unable to load profile. Please try again.',
            style: TextStyle(color: AppColors.textColor, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.cyan),
          child: const Text('Retry'),
        ),
      ],
    );
  }
}
