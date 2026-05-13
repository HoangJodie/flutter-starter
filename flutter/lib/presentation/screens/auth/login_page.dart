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
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_biometric_checkbox.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_continue_divider.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_footer.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_social_button.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_tab_selector.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<StatefulWidget> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> with WidgetsBindingObserver {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController(text: 'johndoe1');
  final TextEditingController _passwordController = TextEditingController(text: 'secret123');
  bool _obscurePassword = true;
  bool _useBiometrics = false;
  bool _isLoginSelected = true;
  late LoginBloc _loginBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loginBloc = LoginBloc(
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
    _loginBloc.close();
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
      _loginBloc.add(
        LoginRequestEvent(
          username: _usernameController.text.trim(),
          password: _passwordController.text,
          useBiometrics: _useBiometrics,
        ),
      );
    }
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
                      _buildCard(context),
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

  Widget _buildCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          AuthTabSelector(
            isLoginSelected: _isLoginSelected,
            onChanged: (isLogin) => setState(() => _isLoginSelected = isLogin),
          ),
          const SizedBox(height: 22),
          Form(
            key: _formKey,
            child: Column(
              children: [
                AuthTextField(
                  controller: _usernameController,
                  label: 'Username',
                  hintText: 'johndoe123',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your username';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hintText: '••••••••',
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: AppColors.cyan,
                    ),
                    onPressed:
                        () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(80, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                AuthBiometricCheckbox(
                  value: _useBiometrics,
                  onChanged:
                      (value) =>
                          setState(() => _useBiometrics = value ?? false),
                ),
                const SizedBox(height: 24),
                BlocBuilder<LoginBloc, LoginState>(
                  builder: (context, state) {
                    final isLoading = state is LoginLoadingState;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: isLoading ? null : _onSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cyan,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            _isLoginSelected ? 'Sign In' : 'Create Account',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed:
                              isLoading
                                  ? null
                                  : () {
                                    _loginBloc.add(
                                      LoginRequestEvent(
                                        username:
                                            _usernameController.text.trim(),
                                        password: _passwordController.text,
                                        useBiometrics: true,
                                      ),
                                    );
                                  },
                          icon: const Icon(
                            Icons.fingerprint,
                            color: AppColors.cyan,
                          ),
                          label: const Text(
                            'Sign in with Biometrics',
                            style: TextStyle(
                              color: AppColors.cyan,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.cyan),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                const AuthContinueDivider(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AuthSocialButton(
                        title: 'Google',
                        icon: Icons.g_mobiledata,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AuthSocialButton(
                        title: 'Facebook',
                        icon: Icons.facebook,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            height: 84,
            width: 84,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline,
              color: AppColors.cyan,
              size: 34,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please enter your details',
          style: TextStyle(fontSize: 15, color: AppColors.textLightGrey),
        ),
      ],
    );
  }
}
