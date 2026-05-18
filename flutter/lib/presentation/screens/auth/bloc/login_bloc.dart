import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/usecases/login_usecase.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_event.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ILoginUseCase loginUseCase;

  LoginBloc({required this.loginUseCase}) : super(LoginInitialState()) {
    on<CheckBiometricSupportEvent>(_onCheckBiometricSupportEvent);
    on<LoginRequestEvent>(_onLoginRequestEvent);
  }

  void _onCheckBiometricSupportEvent(
    CheckBiometricSupportEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(CheckBiometricSupportState(enrolledBiometrics: []));
  }

  Future<void> _onLoginRequestEvent(
    LoginRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    if (event.username.isEmpty || event.password.isEmpty) {
      emit(
        ValidationFailedState(
          isEmailError: event.username.isEmpty,
          isPasswordError: event.password.isEmpty,
          isProducerError: false,
          errorMesssage: 'Please enter both username and password.',
        ),
      );
      return;
    }

    emit(LoginLoadingState());

    final Result<LoginData, ApiError> result = await loginUseCase.login(
      email: event.username,
      password: event.password,
      producerId: '',
    );

    if (result is Success<LoginData, ApiError>) {
      final loginData = result.value;
      if (loginData.success) {
        emit(LoginSuccessfulState(producerId: ''));
      } else {
        emit(IncorrectLoginCredentialsState());
      }
    } else if (result is Failure<LoginData, ApiError>) {
      emit(IncorrectLoginCredentialsState());
    } else {
      emit(LoginSomeErrorState());
    }
  }
}
