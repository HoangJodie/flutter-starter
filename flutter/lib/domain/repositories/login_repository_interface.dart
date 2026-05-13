import 'package:flutter_demo/core/models/result.dart';
import 'package:flutter_demo/domain/entities/login/login_data.dart';

abstract class ILoginRepository {
  Future<Result<LoginData, ApiError>> login({
    required String email,
    required String password,
    required String producerId,
  });
}
