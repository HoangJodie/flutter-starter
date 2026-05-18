import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';
import 'package:flutter_demo/domain/mapper/login/login_data_mapper.dart';
import 'package:flutter_demo/domain/repositories/login_repository_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ILoginRepository)
class LoginRepository implements ILoginRepository {
  final ILoginDataSource _loginDataSource;
  final ITokenStorageService _tokenStorageService;
  final LoginDataMapper _mapper;

  LoginRepository({
    required ILoginDataSource loginDataSource,
    required ITokenStorageService tokenStorageService,
    required LoginDataMapper mapper,
  }) : _loginDataSource = loginDataSource,
       _tokenStorageService = tokenStorageService,
       _mapper = mapper;

  @override
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  }) async {
    try {
      final response = await _loginDataSource.login(
        username: email,
        password: password,
      );

      if (!response.status) {
        return Failure(ApiError(response.errorMessage ?? 'Login failed'));
      }

      // Save token to secure storage
      if (response.token.isNotEmpty) {
        await _tokenStorageService.saveToken(response.token);
      }

      final entity = _mapper.mapToEntity(response);
      return Success(entity);
    } catch (error) {
      return Failure(ApiError(error.toString()));
    }
  }
}
