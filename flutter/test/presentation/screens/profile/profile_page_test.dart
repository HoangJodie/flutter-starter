import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_bloc.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_event.dart';
import 'package:flutter_demo/presentation/screens/profile/bloc/profile_state.dart';
import 'package:flutter_demo/presentation/screens/profile/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../fixtures/test_data.dart';

class MockProfileBloc extends Mock implements ProfileBloc {
  ProfileState _state;
  final addedEvents = <ProfileEvent>[];
  final StreamController<ProfileState> _controller =
      StreamController<ProfileState>.broadcast();

  MockProfileBloc({ProfileState? initialState})
    : _state = initialState ?? ProfileInitialState();

  @override
  ProfileState get state => _state;

  @override
  Stream<ProfileState> get stream => _controller.stream;

  @override
  bool get isClosed => false;

  void emitState(ProfileState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  void add(ProfileEvent event) {
    addedEvents.add(event);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  Widget buildWidget(MockProfileBloc bloc) {
    return MaterialApp(
      routes: {
        '/products': (_) => const Scaffold(body: Text('Products Route')),
        '/login': (_) => const Scaffold(body: Text('Login Route')),
      },
      home: ProfilePage(profileBloc: bloc),
    );
  }

  group('ProfilePage', () {
    testWidgets('renders loading state', (tester) async {
      final bloc = MockProfileBloc(initialState: ProfileLoadingState());
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));

      expect(find.text('Profile Settings'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('renders loaded profile content', (tester) async {
      final bloc = MockProfileBloc(
        initialState: ProfileLoadedState(TestData.createTestProfileEntity()),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));

      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('@testuser'), findsOneWidget);
      expect(find.text('Order History'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('renders failure state and retries', (tester) async {
      final bloc = MockProfileBloc(
        initialState: ProfileFailureState('profile failed'),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));

      expect(
        find.text('Unable to load profile. Please try again.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Retry'));

      expect(bloc.addedEvents.last, isA<FetchProfileEvent>());
    });

    testWidgets('shows snackbar when failure state is emitted', (tester) async {
      final bloc = MockProfileBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      bloc.emitState(ProfileFailureState('profile failed'));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('profile failed'), findsOneWidget);
    });

    testWidgets('navigates to products from bottom nav', (tester) async {
      final bloc = MockProfileBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));

      await tester.tap(find.text('Shop'));
      await tester.pumpAndSettle();

      expect(find.text('Products Route'), findsOneWidget);
    });
  });
}
