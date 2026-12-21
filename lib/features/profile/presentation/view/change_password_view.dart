import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onChangePassword() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final request = ChangePasswordRequestModel(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    context.read<ProfileCubit>().changePassword(request);
  }

  void _handleChangePassword(ProfileState state) {
    if (state.changePassword.data != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully'),
          backgroundColor: Colors.green,
        ),
      );

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      context.read<ProfileCubit>().resetChangePasswordState();
    } else if (state.changePassword.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.changePassword.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );

      context.read<ProfileCubit>().resetChangePasswordState();
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.changePassword != current.changePassword,
      listener: (context, state) {
        _handleChangePassword(state);
      },
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: colors.onPrimary,
          iconTheme: IconThemeData(color: colors.primary),
          title: Text(
            'Change Password',
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s18,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;

              final horizontalPadding = screenWidth < 360
                  ? 18.0
                  : screenWidth < 600
                  ? 28.0
                  : 40.0;

              final contentWidth = screenWidth > 600 ? 500.0 : double.infinity;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentWidth),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 12),

                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_reset_rounded,
                              size: 55,
                              color: colors.primary,
                            ),
                          ),

                          const SizedBox(height: 28),

                          Text(
                            'Change Password',
                            textAlign: TextAlign.center,
                            style: AppStyles.style(
                              locale: locale,
                              fontSize: screenWidth < 360
                                  ? AppStyles.s24
                                  : AppStyles.s28,
                              fontWeight: AppStyles.extraBold,
                              color: colors.onSurface,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Create a strong password to keep your account secure.',
                            textAlign: TextAlign.center,
                            style: AppStyles.style(
                              locale: locale,
                              fontSize: AppStyles.s14,
                              fontWeight: AppStyles.bold,
                              color: colors.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 36),

                          _buildPasswordField(
                            context,
                            label: 'Current Password',
                            hint: 'Enter your current password',
                            controller: _currentPasswordController,
                            obscureText: _obscureCurrentPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureCurrentPassword =
                                    !_obscureCurrentPassword;
                              });
                            },
                          ),

                          const SizedBox(height: 20),

                          _buildPasswordField(
                            context,
                            label: 'New Password',
                            hint: 'Enter your new password',
                            controller: _newPasswordController,
                            obscureText: _obscureNewPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your new password';
                              }

                              if (value.length < 8) {
                                return 'Password must be at least 8 characters';
                              }

                              if (value == _currentPasswordController.text) {
                                return 'New password must be different';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          _buildPasswordField(
                            context,
                            label: 'Confirm New Password',
                            hint: 'Confirm your new password',
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please confirm your password';
                              }

                              if (value != _newPasswordController.text) {
                                return 'Passwords do not match';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          _buildPasswordHint(context),

                          const SizedBox(height: 32),

                          BlocBuilder<ProfileCubit, ProfileState>(
                            buildWhen: (previous, current) =>
                                previous.changePassword.isLoading !=
                                current.changePassword.isLoading,
                            builder: (context, state) {
                              return AppGradientButton(
                                text: state.changePassword.isLoading
                                    ? 'Changing Password...'
                                    : 'Change Password',
                                onPressed: state.changePassword.isLoading
                                    ? () {}
                                    : _onChangePassword,
                              );
                            },
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    BuildContext context, {
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.style(
            locale: locale,
            fontSize: AppStyles.s13,
            fontWeight: AppStyles.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator:
              validator ??
              (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your current password';
                }
                return null;
              },
          style: AppStyles.style(
            locale: locale,
            fontSize: AppStyles.s13,
            fontWeight: AppStyles.medium,
            color: colors.onSurface,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: colors.primary,
              size: 20,
            ),
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: colors.onSurfaceVariant,
                size: 20,
              ),
            ),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: colors.outline.withValues(alpha: 0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: colors.primary, width: 1.3),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: colors.error),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordHint(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: colors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Use at least 8 characters for your new password. A combination of letters, numbers, and symbols is recommended.',
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s12,
                fontWeight: AppStyles.bold,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
