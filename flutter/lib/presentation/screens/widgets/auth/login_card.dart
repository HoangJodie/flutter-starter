import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_bloc.dart';
import 'package:flutter_demo/presentation/screens/auth/bloc/login_state.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_biometric_checkbox.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_continue_divider.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_social_button.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_tab_selector.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/auth_text_field.dart';
import 'package:flutter_demo/presentation/screens/widgets/auth/login_header.dart';

class LoginCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool useBiometrics;
  final bool isLoginSelected;
  final ValueChanged<bool> onLoginSelectedChanged;
  final VoidCallback onPasswordVisibilityToggle;
  final ValueChanged<bool?> onBiometricsChanged;
  final VoidCallback onSubmit;
  final VoidCallback onBiometricSubmit;

  const LoginCard({
    super.key,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.useBiometrics,
    required this.isLoginSelected,
    required this.onLoginSelectedChanged,
    required this.onPasswordVisibilityToggle,
    required this.onBiometricsChanged,
    required this.onSubmit,
    required this.onBiometricSubmit,
  });

  @override
  Widget build(BuildContext context) {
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
          const LoginHeader(),
          const SizedBox(height: 24),
          AuthTabSelector(
            isLoginSelected: isLoginSelected,
            onChanged: onLoginSelectedChanged,
          ),
          const SizedBox(height: 22),
          Form(
            key: formKey,
            child: Column(
              children: [
                AuthTextField(
                  controller: usernameController,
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
                  controller: passwordController,
                  label: 'Password',
                  hintText: '••••••••',
                  obscureText: obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.cyan,
                    ),
                    onPressed: onPasswordVisibilityToggle,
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
                  value: useBiometrics,
                  onChanged: onBiometricsChanged,
                ),
                const SizedBox(height: 24),
                BlocBuilder<LoginBloc, LoginState>(
                  builder: (context, state) {
                    final isLoading = state is LoginLoadingState;
                    return _LoginActions(
                      isLoading: isLoading,
                      isLoginSelected: isLoginSelected,
                      onSubmit: onSubmit,
                      onBiometricSubmit: onBiometricSubmit,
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
}

class _LoginActions extends StatelessWidget {
  final bool isLoading;
  final bool isLoginSelected;
  final VoidCallback onSubmit;
  final VoidCallback onBiometricSubmit;

  const _LoginActions({
    required this.isLoading,
    required this.isLoginSelected,
    required this.onSubmit,
    required this.onBiometricSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: isLoading ? null : onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.cyan,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(
            isLoginSelected ? 'Sign In' : 'Create Account',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: isLoading ? null : onBiometricSubmit,
          icon: const Icon(Icons.fingerprint, color: AppColors.cyan),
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
  }
}
