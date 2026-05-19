import 'dart:convert';

import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

abstract class IProfileLocalDataSource {
  Future<void> saveProfile(ProfileModel profile);
  Future<ProfileModel?> getProfile();
}

@LazySingleton(as: IProfileLocalDataSource)
class ProfileLocalDataSource implements IProfileLocalDataSource {
  static const _profileBoxName = 'profile_db';
  static const _profileKey = 'profile_data';

  @override
  Future<ProfileModel?> getProfile() async {
    final box = await _openBox();
    final raw = box.get(_profileKey);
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
    final box = await _openBox();
    await box.put(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<Box<String>> _openBox() async {
    if (Hive.isBoxOpen(_profileBoxName)) {
      return Hive.box<String>(_profileBoxName);
    }

    return Hive.openBox<String>(_profileBoxName);
  }
}
