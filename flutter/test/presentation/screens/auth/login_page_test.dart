import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_bloc.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_event.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_state.dart';
import 'package:flutter_demo/presentation/screens/auth/login_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class MockLoginBloc extends Mock implements LoginBloc {
  LoginState _state;
  final addedEvents = <LoginEvent>[];
  final StreamController<LoginState> _controller =
      StreamController<LoginState>.broadcast();

  MockLoginBloc({LoginState? initialState})
    : _state = initialState ?? LoginInitialState();

  @override
  LoginState get state => _state;

  @override
  Stream<LoginState> get stream => _controller.stream;

  @override
  bool get isClosed => false;

  void emitState(LoginState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  void add(LoginEvent event) {
    addedEvents.add(event);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  Widget buildWidget(MockLoginBloc bloc) {
    return MaterialApp(
      routes: {'/products': (_) => const Scaffold(body: Text('Products'))},
      home: LoginPage(loginBloc: bloc),
    );
  }

  group('LoginPage', () {
    testWidgets('renders login form and dispatches initial biometric check', (
      tester,
    ) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      await tester.pump();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Sign in with Biometrics'), findsOneWidget);
      expect(bloc.addedEvents, contains(isA<CheckBiometricSupportEvent>()));
    });

    testWidgets('toggles password visibility, tab, and biometrics checkbox', (
      tester,
    ) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();
      expect(find.byIcon(Icons.visibility), findsOneWidget);

      await tester.tap(find.text('Sign Up'));
      await tester.pump();
      expect(find.text('Create Account'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
    });

    testWidgets('submits login and biometric login events', (tester) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      await tester.pump();

      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      await tester.ensureVisible(find.text('Sign in with Biometrics'));
      await tester.tap(find.text('Sign in with Biometrics'));
      await tester.pump();

      final loginEvents = bloc.addedEvents.whereType<LoginRequestEvent>();
      expect(loginEvents.length, 2);
      expect(loginEvents.first.useBiometrics, isFalse);
      expect(loginEvents.last.useBiometrics, isTrue);
    });

    testWidgets('shows validation snackbar', (tester) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      await tester.pump();

      bloc.emitState(
        ValidationFailedState(
          isEmailError: true,
          isPasswordError: true,
          isProducerError: false,
          errorMesssage: 'Invalid form',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Invalid form'), findsOneWidget);
    });

    testWidgets('shows incorrect credential snackbar', (tester) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      bloc.emitState(IncorrectLoginCredentialsState());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Incorrect username or password.'), findsOneWidget);
    });

    testWidgets('navigates to products on successful login', (tester) async {
      final bloc = MockLoginBloc();
      addTearDown(bloc.close);

      await tester.pumpWidget(buildWidget(bloc));
      bloc.emitState(LoginSuccessfulState(producerId: ''));
      await tester.pumpAndSettle();

      expect(find.text('Products'), findsOneWidget);
    });
  });
}
