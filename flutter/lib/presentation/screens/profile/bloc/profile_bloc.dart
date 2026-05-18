import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/profile/profile_entity.dart';
import 'package:flutter_demo/domain/usecases/profile_usecase.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_event.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_state.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileUseCase profileUseCase;

  ProfileBloc({required this.profileUseCase}) : super(ProfileInitialState()) {
    on<FetchProfileEvent>(_onFetchProfile);
  }

  Future<void> _onFetchProfile(
    FetchProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoadingState());
    final result = await profileUseCase.getProfile();
    if (result is Success<ProfileEntity, ApiError>) {
      emit(ProfileLoadedState(result.value));
    } else if (result is Failure<ProfileEntity, ApiError>) {
      emit(ProfileFailureState(result.exception.errorCode));
    } else {
      emit(ProfileFailureState('Unknown error while loading profile'));
    }
  }
}
