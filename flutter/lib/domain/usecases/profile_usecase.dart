import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/repositories/profile_repository_interface.dart';

class ProfileUseCase {
  final IProfileRepository repository;

  ProfileUseCase({required this.repository});

  Future<Result<ProfileEntity, ApiError>> getProfile() {
    return repository.getProfile();
  }
}
