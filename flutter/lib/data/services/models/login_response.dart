class LoginResponse {
  final bool status;
  final String? errorMessage;
  final String token;

  LoginResponse({required this.status, this.errorMessage, required this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as bool? ?? false;
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final token = data['token'] as String? ?? '';
    final error = json['error'] as Map<String, dynamic>?;

    return LoginResponse(
      status: status,
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
      token: token,
    );
  }
}
