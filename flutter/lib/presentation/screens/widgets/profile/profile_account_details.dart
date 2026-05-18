import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile_info_item.dart';

class ProfileAccountDetails extends StatelessWidget {
  final ProfileEntity profile;

  const ProfileAccountDetails({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Account Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Edit Details',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProfileInfoItem(title: 'Email Address', value: profile.email),
          ProfileInfoItem(title: 'First Name', value: profile.firstName),
          ProfileInfoItem(title: 'Last Name', value: profile.lastName),
          ProfileInfoItem(title: 'Age', value: '${profile.age}'),
        ],
      ),
    );
  }
}
