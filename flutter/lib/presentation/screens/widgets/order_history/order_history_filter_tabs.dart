import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/order_history/bloc/order_history_filter.dart';

class OrderHistoryFilterTabs extends StatelessWidget {
  final OrderHistoryFilter selectedFilter;
  final ValueChanged<OrderHistoryFilter> onFilterSelected;

  const OrderHistoryFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        border: Border(
          bottom: BorderSide(
            color: AppColors.paleSky.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children:
            OrderHistoryFilter.values.map((filter) {
              final isSelected = filter == selectedFilter;
              return Expanded(
                // dàn đều theo chiều ngang
                child: InkWell(
                  onTap: () => onFilterSelected(filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color:
                              isSelected
                                  ? AppColors.cyan
                                  : AppColors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      filter.label,
                      textAlign: TextAlign.center, // căn giữa text
                      style: TextStyle(
                        color: isSelected ? AppColors.cyan : AppColors.paleSky,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
