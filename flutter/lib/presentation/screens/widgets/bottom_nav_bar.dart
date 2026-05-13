import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';

typedef BottomNavBarTapCallback = void Function(int index);

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final BottomNavBarTapCallback onTap;

  const BottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final navItems = [
      {'icon': Icons.home_rounded, 'label': 'Shop'},
      {'icon': Icons.grid_view_rounded, 'label': 'Categories'},
      {'icon': Icons.bookmark_border, 'label': 'Saved'},
      {'icon': Icons.person_outline, 'label': 'Profile'},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children:
            navItems.asMap().entries.map((entry) {
              final index = entry.key;
              final data = entry.value;
              final isSelected = selectedIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.cyan
                                  : AppColors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          data['icon'] as IconData,
                          size: 22,
                          color:
                              isSelected ? AppColors.white : AppColors.paleSky,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              isSelected
                                  ? AppColors.textColor
                                  : AppColors.paleSky,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
