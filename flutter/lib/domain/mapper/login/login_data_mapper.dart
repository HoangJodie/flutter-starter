import 'package:flutter_demo/data/services/models/login_response.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoginDataMapper {
  LoginData mapToEntity(LoginResponse data) {
    return LoginData(
      success: data.status,
      token: data.token,
      errorMessage: data.errorMessage,
    );
  }
}
