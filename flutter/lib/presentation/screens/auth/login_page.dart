import 'package:flutter_demo/data/data_sources/login_data_source.dart';
import 'package:flutter_demo/data/repositories/login_repository.dart';
import 'package:flutter_demo/data/services/storage/token_storage_service.dart';
import 'package:flutter_demo/domain/usecases/login_usecase.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/routes/routers.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_bloc.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_event.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_footer.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/login_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  final LoginBloc? loginBloc;

  const LoginPage({super.key, this.loginBloc});

  @override
  State<StatefulWidget> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> with WidgetsBindingObserver {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController(
    text: 'johndoe1',
  );
  final TextEditingController _passwordController = TextEditingController(
    text: 'secret123',
  );
  bool _obscurePassword = true;
  bool _useBiometrics = false;
  bool _isLoginSelected = true;
  late LoginBloc _loginBloc;
  late final bool _ownsLoginBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsLoginBloc = widget.loginBloc == null;
    _loginBloc =
        widget.loginBloc ??
        LoginBloc(
          loginUseCase: LoginUseCase(
            LoginRepository(
              loginDataSource: LoginDataSource(),
              tokenStorageService: TokenStorageService(),
            ),
          ),
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loginBloc.add(CheckBiometricSupportEvent());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _usernameController.dispose();
    _passwordController.dispose();
    if (_ownsLoginBloc) {
      _loginBloc.close();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loginBloc.add(CheckBiometricSupportEvent());
    }
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      _requestLogin(useBiometrics: _useBiometrics);
    }
  }

  void _requestLogin({required bool useBiometrics}) {
    _loginBloc.add(
      LoginRequestEvent(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        useBiometrics: useBiometrics,
      ),
    );
  }

  void _loginListener(BuildContext context, LoginState state) {
    if (state is LoginLoadingState) {
      LoadingHelper.show();
      return;
    }

    if (LoadingHelper.isShow) {
      LoadingHelper.dismiss();
    }

    if (state is ValidationFailedState) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.errorMesssage)));
    }

    if (state is IncorrectLoginCredentialsState) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect username or password.')),
      );
    }

    if (state is LoginSuccessfulState) {
      Navigator.pushReplacementNamed(context, AppRouter.productsRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>.value(
      value: _loginBloc,
      child: Scaffold(
        backgroundColor: AppColors.lightBlue.withOpacity(0.24),
        body: SafeArea(
          child: BlocListener<LoginBloc, LoginState>(
            listener: _loginListener,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      LoginCard(
                        formKey: _formKey,
                        usernameController: _usernameController,
                        passwordController: _passwordController,
                        obscurePassword: _obscurePassword,
                        useBiometrics: _useBiometrics,
                        isLoginSelected: _isLoginSelected,
                        onLoginSelectedChanged:
                            (isLogin) =>
                                setState(() => _isLoginSelected = isLogin),
                        onPasswordVisibilityToggle:
                            () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                        onBiometricsChanged:
                            (value) =>
                                setState(() => _useBiometrics = value ?? false),
                        onSubmit: _onSubmit,
                        onBiometricSubmit:
                            () => _requestLogin(useBiometrics: true),
                      ),
                      const SizedBox(height: 18),
                      const AuthFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
