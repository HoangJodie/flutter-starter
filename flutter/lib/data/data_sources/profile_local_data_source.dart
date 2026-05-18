import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:injectable/injectable.dart';

abstract class IProfileLocalDataSource {
  Future<void> saveProfile(ProfileModel profile);
  Future<ProfileModel?> getProfile();
}

@LazySingleton(as: IProfileLocalDataSource)
class ProfileLocalDataSource implements IProfileLocalDataSource {
  static const _profileKey = 'profile_data';

  @override
  Future<ProfileModel?> getProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return ProfileModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProfile(ProfileModel profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }
}
