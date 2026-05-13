import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';

abstract class IProfileRepository {
  Future<Result<ProfileEntity, ApiError>> getProfile();
}
