import 'package:flutter/material.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_account_details.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_option_tile.dart';

class ProfileContent extends StatelessWidget {
  final ProfileEntity profile;
  final VoidCallback onOrderHistoryTap;
  final VoidCallback onLogoutTap;

  const ProfileContent({
    super.key,
    required this.profile,
    required this.onOrderHistoryTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeText =
        profile.role.isEmpty ? 'MEMBER' : profile.role.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileCard(profile: profile, badgeText: badgeText),
        const SizedBox(height: 20),
        ProfileAccountDetails(profile: profile),
        const SizedBox(height: 20),
        ProfileOptionTile(
          icon: Icons.history,
          title: 'Order History',
          onTap: onOrderHistoryTap,
        ),
        const SizedBox(height: 12),
        ProfileOptionTile(
          icon: Icons.logout,
          title: 'Logout',
          onTap: onLogoutTap,
          iconColor: AppColors.red,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
