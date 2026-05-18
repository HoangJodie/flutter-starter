import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/repositories/login_repository_interface.dart';
import 'package:injectable/injectable.dart';

abstract class ILoginUseCase {
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  });
}

@Injectable(as: ILoginUseCase)
class LoginUseCase implements ILoginUseCase {
  final ILoginRepository _loginRepository;

  LoginUseCase(this._loginRepository);

  @override
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  }) {
    return _loginRepository.login(
      email: email,
      password: password,
      producerId: producerId,
    );
  }
}
