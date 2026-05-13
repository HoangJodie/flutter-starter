import 'package:flutter/material.dart';

@immutable
abstract class LoginEvent {}

class LoginInitialEvent extends LoginEvent {}

class CheckBiometricSupportEvent extends LoginEvent {}

class LoginRequestEvent extends LoginEvent {
  final String username;
  final String password;
  final bool useBiometrics;

  LoginRequestEvent({
    required this.username,
    required this.password,
    required this.useBiometrics,
  });
}
