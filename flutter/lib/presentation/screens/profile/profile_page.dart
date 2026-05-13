import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/data/repositories/profile_repository.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_bloc.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_event.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/bottom_nav_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile_info_item.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileBloc _profileBloc;
  int selectedNavIndex = 3;

  @override
  void initState() {
    super.initState();
    _profileBloc = ProfileBloc(
      profileUseCase: ProfileUseCase(
        repository: ProfileRepository(
          profileDataSource: ProfileDataSource(),
          profileLocalDataSource: ProfileLocalDataSource(),
        ),
      ),
    )..add(FetchProfileEvent());
  }

  @override
  void dispose() {
    _profileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _profileBloc,
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textColor),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text(
            'Profile Settings',
            style: TextStyle(
              color: AppColors.textColor,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: AppColors.textColor,
              ),
              onPressed: () {},
            ),
          ],
        ),
        body: BlocListener<ProfileBloc, ProfileState>(
          listener: _onProfileStateChanged,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoadedState) {
                    return _buildProfileContent(state.profile);
                  }
                  if (state is ProfileLoadingState ||
                      state is ProfileInitialState) {
                    return const SizedBox(
                      height: 280,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.cyan),
                      ),
                    );
                  }
                  if (state is ProfileFailureState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 40),
                        const Center(
                          child: Text(
                            'Unable to load profile. Please try again.',
                            style: TextStyle(
                              color: AppColors.textColor,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed:
                              () => _profileBloc.add(FetchProfileEvent()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cyan,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomNavBar(
          selectedIndex: selectedNavIndex,
          onTap: (index) {
            setState(() {
              selectedNavIndex = index;
            });
            if (index == 0) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRouter.productsRoute,
                (route) => false,
              );
            }
          },
        ),
      ),
    );
  }

  void _onProfileStateChanged(BuildContext context, ProfileState state) {
    if (state is ProfileLoadingState) {
      LoadingHelper.show();
      return;
    }
    if (LoadingHelper.isShow) {
      LoadingHelper.dismiss();
    }
    if (state is ProfileFailureState) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
    }
  }

  Widget _buildProfileContent(ProfileEntity profile) {
    final badgeText =
        profile.role.isEmpty ? 'MEMBER' : profile.role.toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildProfileCard(profile, badgeText),
        const SizedBox(height: 20),
        _buildAccountDetails(profile),
        const SizedBox(height: 20),
        _buildOptionTile(
          icon: Icons.history,
          title: 'Order History',
          onTap: () {},
        ),
        const SizedBox(height: 12),
        _buildOptionTile(
          icon: Icons.logout,
          title: 'Logout',
          onTap: () async {
            final navigator = Navigator.of(context);
            await TokenStorageService().clearToken();
            navigator.pushNamedAndRemoveUntil(
              AppRouter.loginRoute,
              (route) => false,
            );
          },
          iconColor: AppColors.red,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildProfileCard(ProfileEntity profile, String badgeText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          const BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.07),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightGrey,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.person, size: 56, color: AppColors.paleSky),
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cyan,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.edit, size: 16, color: AppColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${profile.firstName} ${profile.lastName}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '@${profile.username}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.cyan,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.blueSec,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.cyan,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDetails(ProfileEntity profile) {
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

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.textColor,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.paleSky,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
