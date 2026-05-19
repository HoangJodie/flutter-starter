import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/profile_data_source.dart';
import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/mapper/profile/profile_mapper.dart';
import 'package:flutter_demo/domain/repositories/profile_repository_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IProfileRepository)
class ProfileRepository implements IProfileRepository {
  final IProfileDataSource _profileDataSource;
  final IProfileLocalDataSource _profileLocalDataSource;
  final ProfileMapper _mapper;

  ProfileRepository({
    required IProfileDataSource profileDataSource,
    required IProfileLocalDataSource profileLocalDataSource,
    required ProfileMapper mapper,
  }) : _profileDataSource = profileDataSource,
       _profileLocalDataSource = profileLocalDataSource,
       _mapper = mapper;

  @override
  Future<Result<ProfileEntity, ApiError>> getProfile() async {
    final cachedProfile = await _profileLocalDataSource.getProfile();
    if (cachedProfile != null) {
      return Success(_mapper.mapToEntity(cachedProfile));
    }

    try {
      final response = await _profileDataSource.getCurrentUserProfile();
      if (!response.status || response.data == null) {
        return Failure(
          ApiError(response.errorMessage ?? 'Failed to load profile'),
        );
      }

      final profileData = response.data!;
      await _profileLocalDataSource.saveProfile(profileData);
      return Success(_mapper.mapToEntity(profileData));
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }
}
