import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/orders/order_item_entity.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/utilities/formats.dart';

class OrderHistoryItemSummary extends StatelessWidget {
  final List<OrderItemEntity> items;

  const OrderHistoryItemSummary({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text(
        'No items',
        style: TextStyle(color: AppColors.paleSky, fontSize: 13),
      );
    }

    return Column(
      children:
          items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.paleSky,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Product #${item.productId} x${item.quantity}',
                      style: const TextStyle(
                        color: AppColors.textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '\$${Formats.formatNumberDecimal(item.subtotal)}',
                    style: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}
