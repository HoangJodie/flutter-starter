import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_account_details.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_card.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_content.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_failure_view.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile/profile_option_tile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/test_data.dart';

void main() {
  Widget buildWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('ProfileCard', () {
    testWidgets('renders profile identity and badge', (tester) async {
      final profile = TestData.createTestProfileEntity();

      await tester.pumpWidget(
        buildWidget(ProfileCard(profile: profile, badgeText: 'USER')),
      );

      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('@testuser'), findsOneWidget);
      expect(find.text('USER'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
    });
  });

  group('ProfileAccountDetails', () {
    testWidgets('renders account fields', (tester) async {
      final profile = TestData.createTestProfileEntity();

      await tester.pumpWidget(
        buildWidget(ProfileAccountDetails(profile: profile)),
      );

      expect(find.text('Account Details'), findsOneWidget);
      expect(find.text('Edit Details'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text(profile.email), findsOneWidget);
      expect(find.text('First Name'), findsOneWidget);
      expect(find.text(profile.firstName), findsWidgets);
      expect(find.text('Last Name'), findsOneWidget);
      expect(find.text(profile.lastName), findsWidgets);
      expect(find.text('Age'), findsOneWidget);
      expect(find.text('${profile.age}'), findsOneWidget);
    });
  });

  group('ProfileOptionTile', () {
    testWidgets('renders title and calls onTap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        buildWidget(
          ProfileOptionTile(
            icon: Icons.history,
            title: 'Order History',
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Order History'), findsOneWidget);
      expect(find.byIcon(Icons.history), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);

      await tester.tap(find.text('Order History'));

      expect(tapped, isTrue);
    });
  });

  group('ProfileFailureView', () {
    testWidgets('renders retry state and calls retry', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        buildWidget(ProfileFailureView(onRetry: () => retried = true)),
      );

      expect(
        find.text('Unable to load profile. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));

      expect(retried, isTrue);
    });
  });

  group('ProfileContent', () {
    testWidgets('renders profile sections and triggers actions', (tester) async {
      final profile = TestData.createTestProfileEntity(role: '');
      var orderTapped = false;
      var logoutTapped = false;

      await tester.pumpWidget(
        buildWidget(
          ProfileContent(
            profile: profile,
            onOrderHistoryTap: () => orderTapped = true,
            onLogoutTap: () => logoutTapped = true,
          ),
        ),
      );

      expect(find.text('MEMBER'), findsOneWidget);
      expect(find.text('Order History'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      await tester.ensureVisible(find.text('Order History'));
      await tester.tap(find.text('Order History'));
      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));

      expect(orderTapped, isTrue);
      expect(logoutTapped, isTrue);
    });
  });
}
