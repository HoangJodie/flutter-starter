import 'dart:convert';

class ProfileResponse {
  final bool status;
  final String? errorMessage;
  final ProfileModel? data;

  ProfileResponse({required this.status, this.errorMessage, this.data});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as bool? ?? false;
    final data = json['data'] as Map<String, dynamic>?;
    final error = json['error'] as Map<String, dynamic>?;

    return ProfileResponse(
      status: status,
      errorMessage:
          error != null ? error.toString() : json['message'] as String?,
      data: data != null ? ProfileModel.fromJson(data) : null,
    );
  }
}

class ProfileModel {
  final int id;
  final String username;
  final String email;
  final int age;
  final String role;
  final String firstName;
  final String lastName;

  ProfileModel({
    required this.id,
    required this.username,
    required this.email,
    required this.age,
    required this.role,
    required this.firstName,
    required this.lastName,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      role: json['role'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'age': age,
      'role': role,
      'firstName': firstName,
      'lastName': lastName,
    };
  }

  @override
  String toString() => jsonEncode(toJson());
}
