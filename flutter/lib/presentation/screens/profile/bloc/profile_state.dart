import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';

abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileLoadingState extends ProfileState {}

class ProfileLoadedState extends ProfileState {
  final ProfileEntity profile;

  ProfileLoadedState(this.profile);
}

class ProfileFailureState extends ProfileState {
  final String errorMessage;

  ProfileFailureState(this.errorMessage);
}
