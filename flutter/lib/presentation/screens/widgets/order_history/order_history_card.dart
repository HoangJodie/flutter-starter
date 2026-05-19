import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/orders/order_entity.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_history_item_summary.dart';
import 'package:flutter_demo/presentation/screens/widgets/order_history/order_status_badge.dart';
import 'package:flutter_demo/presentation/utilities/formats.dart';

class OrderHistoryCard extends StatelessWidget {
  final OrderEntity order;

  const OrderHistoryCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGreyBorder),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'ORDER #ORD-${order.id.toString().padLeft(5, '0')}',
                  style: const TextStyle(
                    color: AppColors.paleSky,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '\$${Formats.formatNumberDecimal(order.totalAmount)}',
            style: const TextStyle(
              color: AppColors.textColor,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.payment_outlined,
            label: _formatPaymentMethod(order.paymentMethod),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.location_on_outlined,
            label:
                order.shippingAddress.isEmpty
                    ? 'No shipping address'
                    : order.shippingAddress,
          ),
          const SizedBox(height: 10),
          OrderHistoryItemSummary(items: order.items),
        ],
      ),
    );
  }

  String _formatPaymentMethod(String value) {
    if (value.isEmpty) return 'No payment method';
    return value
        .split('_')
        .map(
          (word) =>
              word.isEmpty
                  ? word
                  : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.paleSky, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.paleSky,
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
