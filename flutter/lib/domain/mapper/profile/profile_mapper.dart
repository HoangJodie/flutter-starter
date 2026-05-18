import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProfileMapper {
  ProfileEntity mapToEntity(ProfileModel data) {
    return ProfileEntity(
      id: data.id,
      username: data.username,
      email: data.email,
      age: data.age,
      role: data.role,
      firstName: data.firstName,
      lastName: data.lastName,
    );
  }
}
