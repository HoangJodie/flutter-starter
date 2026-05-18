import 'package:flutter_demo/data/data_sources/profile_local_data_source.dart';
import 'package:flutter_demo/data/services/models/profile_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProfileLocalDataSource', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('returns null when no profile is saved', () async {
      final dataSource = ProfileLocalDataSource();

      final profile = await dataSource.getProfile();

      expect(profile, isNull);
    });

    test('saves and returns profile data', () async {
      final dataSource = ProfileLocalDataSource();
      final profile = ProfileModel(
        id: 1,
        username: 'johndoe',
        email: 'john@example.com',
        age: 30,
        role: 'user',
        firstName: 'John',
        lastName: 'Doe',
      );

      await dataSource.saveProfile(profile);
      final savedProfile = await dataSource.getProfile();

      expect(savedProfile?.id, 1);
      expect(savedProfile?.username, 'johndoe');
      expect(savedProfile?.email, 'john@example.com');
    });

    test('returns null when saved profile JSON is invalid', () async {
      SharedPreferences.setMockInitialValues({'profile_data': 'not-json'});
      final dataSource = ProfileLocalDataSource();

      final profile = await dataSource.getProfile();

      expect(profile, isNull);
    });
  });
}
