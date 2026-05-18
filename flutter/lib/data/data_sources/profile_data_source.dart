import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:injectable/injectable.dart';

abstract class IProfileDataSource {
  Future<ProfileResponse> getCurrentUserProfile();
}

@LazySingleton(as: IProfileDataSource)
class ProfileDataSource implements IProfileDataSource {
  final NetworkServiceShared _networkServiceShared;

  ProfileDataSource({required NetworkServiceShared networkServiceShared})
    : _networkServiceShared = networkServiceShared;

  @override
  Future<ProfileResponse> getCurrentUserProfile() async {
    final response = await _networkServiceShared.abpNetworkClient.get(
      APIConfig.getCurrentUserProfile,
    );

    if (response is Map<String, dynamic>) {
      return ProfileResponse.fromJson(response);
    }

    return ProfileResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
