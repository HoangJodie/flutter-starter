import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/data/repositories/profile_repository.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_bloc.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_event.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/bottom_nav_bar.dart';
import 'package:flutter_demo/presentation/screens/widgets/common/page_header.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_content.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_failure_view.dart';

class ProfilePage extends StatefulWidget {
  final ProfileBloc? profileBloc;

  const ProfilePage({super.key, this.profileBloc});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileBloc _profileBloc;
  late final bool _ownsProfileBloc;
  int selectedNavIndex = 3;

  @override
  void initState() {
    super.initState();
    _ownsProfileBloc = widget.profileBloc == null;
    _profileBloc =
        widget.profileBloc ??
        (ProfileBloc(
          profileUseCase: ProfileUseCase(
            repository: ProfileRepository(
              profileDataSource: ProfileDataSource(),
              profileLocalDataSource: ProfileLocalDataSource(),
            ),
          ),
        )..add(FetchProfileEvent()));
  }

  @override
  void dispose() {
    if (_ownsProfileBloc) {
      _profileBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _profileBloc,
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        appBar: PageHeader(
          title: 'Profile Settings',
          onBack: () => Navigator.of(context).maybePop(),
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
                    return ProfileContent(
                      profile: state.profile,
                      onOrderHistoryTap: () {},
                      onLogoutTap: _logout,
                    );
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
                    return ProfileFailureView(
                      onRetry: () => _profileBloc.add(FetchProfileEvent()),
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

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    await TokenStorageService().clearToken();
    navigator.pushNamedAndRemoveUntil(AppRouter.loginRoute, (route) => false);
  }
}
