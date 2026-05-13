class LoginData {
  final bool success;
  final String token;
  final String? errorMessage;

  LoginData({required this.success, required this.token, this.errorMessage});

  @override
  String toString() {
    return 'LoginData(success: $success, token: $token, errorMessage: $errorMessage)';
  }
}
