import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class OrderStatusBadge extends StatelessWidget {
  final String status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final badgeColors = _colorsFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.isEmpty ? 'UNKNOWN' : status.toUpperCase(),
        style: TextStyle(
          color: badgeColors.foreground,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  _BadgeColors _colorsFor(String value) {
    switch (value.toLowerCase()) {
      case 'delivered':
      case 'completed':
        return const _BadgeColors(
          background: AppColors.greenSec,
          foreground: AppColors.greenDark,
        );
      case 'shipped':
      case 'processing':
        return const _BadgeColors(
          background: AppColors.blueSec,
          foreground: AppColors.blue,
        );
      case 'cancelled':
      case 'canceled':
        return const _BadgeColors(
          background: AppColors.redSec,
          foreground: AppColors.red,
        );
      case 'pending':
      default:
        return const _BadgeColors(
          background: AppColors.peach,
          foreground: AppColors.pumpkin,
        );
    }
  }
}

class _BadgeColors {
  final Color background;
  final Color foreground;

  const _BadgeColors({required this.background, required this.foreground});
}
