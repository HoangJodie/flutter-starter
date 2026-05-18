import 'package:flutter_demo/data/services/apis/application_service_shared.dart';
import 'package:flutter_demo/data/services/config/api_config.dart';
import 'package:flutter_demo/data/services/models/login_response.dart';
import 'package:injectable/injectable.dart';

abstract class ILoginDataSource {
  Future<LoginResponse> login({
    required String username,
    required String password,
  });
}

@LazySingleton(as: ILoginDataSource)
class LoginDataSource implements ILoginDataSource {
  final NetworkServiceShared _networkServiceShared;

  LoginDataSource({required NetworkServiceShared networkServiceShared})
    : _networkServiceShared = networkServiceShared;

  @override
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final data = {'username': username, 'password': password};

    final response = await _networkServiceShared.abpNetworkClient.post(
      APIConfig.login,
      data: data,
    );

    if (response is Map<String, dynamic>) {
      return LoginResponse.fromJson(response);
    }

    return LoginResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
