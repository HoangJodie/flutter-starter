import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

class CheckoutPaymentMethodCard extends StatelessWidget {
  final String paymentMethod;
  final bool selected;
  final VoidCallback onTap;

  const CheckoutPaymentMethodCard({
    super.key,
    required this.paymentMethod,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.cyan : AppColors.lightGreyBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.lightBlue.withOpacity(0.35),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_icon, color: AppColors.textColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _label,
                    style: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    paymentMethod,
                    style: const TextStyle(
                      color: AppColors.paleSky,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.cyan : AppColors.gray,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  IconData get _icon {
    if (paymentMethod.contains('cash')) return Icons.payments_outlined;
    if (paymentMethod.contains('paypal') || paymentMethod.contains('wallet')) {
      return Icons.account_balance_wallet_outlined;
    }
    return Icons.credit_card;
  }

  String get _label {
    return paymentMethod
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
