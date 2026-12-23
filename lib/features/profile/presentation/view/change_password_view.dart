import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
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

  // ==================== CHANGE PASSWORD ====================

  void _onChangePassword() {
    final cubit = context.read<ProfileCubit>();

    if (cubit.state.changePassword.isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final request = ChangePasswordRequestModel(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    cubit.changePassword(request);
  }

  // ==================== HANDLE RESPONSE ====================

  void _handleChangePassword(ProfileState state) {
    final result = state.changePassword;
    final localization = AppLocalizations.of(context);
    final cubit = context.read<ProfileCubit>();

    if (result.data != null) {
      AppSnackBar.showSuccess(
        context,
        message: localization.passwordChangedSuccessfully,
      );

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      cubit.resetChangePasswordState();
    } else if (result.errorMessage != null) {
      AppSnackBar.showError(
        context,
        message: localization.passwordChangeFailed,
      );

      cubit.resetChangePasswordState();
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    final localization = AppLocalizations.of(context);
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
          iconTheme: IconThemeData(color: colors.primary),
          title: Text(
            localization.changePassword,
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
                      child: BlocBuilder<ProfileCubit, ProfileState>(
                        buildWhen: (previous, current) =>
                            previous.changePassword.isLoading !=
                            current.changePassword.isLoading,
                        builder: (context, state) {
                          final isLoading = state.changePassword.isLoading;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 12),

                              // PASSWORD ICON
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

                              // TITLE
                              Text(
                                localization.changePassword,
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

                              // DESCRIPTION
                              Text(
                                localization.changePasswordDescription,
                                textAlign: TextAlign.center,
                                style: AppStyles.style(
                                  locale: locale,
                                  fontSize: AppStyles.s14,
                                  fontWeight: AppStyles.bold,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),

                              const SizedBox(height: 36),

                              // CURRENT PASSWORD
                              _buildPasswordField(
                                context,
                                isLoading: isLoading,
                                label: localization.currentPassword,
                                hint: localization.enterCurrentPassword,
                                controller: _currentPasswordController,
                                obscureText: _obscureCurrentPassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscureCurrentPassword =
                                        !_obscureCurrentPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return localization
                                        .pleaseEnterCurrentPassword;
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 20),

                              // NEW PASSWORD
                              _buildPasswordField(
                                context,
                                isLoading: isLoading,
                                label: localization.newPassword,
                                hint: localization.enterNewPassword,
                                controller: _newPasswordController,
                                obscureText: _obscureNewPassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscureNewPassword = !_obscureNewPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return localization.pleaseEnterNewPassword;
                                  }

                                  if (value.length < 8) {
                                    return localization.passwordMinimumLength;
                                  }

                                  if (value ==
                                      _currentPasswordController.text) {
                                    return localization
                                        .newPasswordMustBeDifferent;
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 20),

                              // CONFIRM PASSWORD
                              _buildPasswordField(
                                context,
                                label: localization.confirmNewPassword,
                                hint: localization.confirmYourNewPassword,
                                controller: _confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                isLoading: isLoading,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return localization.pleaseConfirmPassword;
                                  }

                                  if (value != _newPasswordController.text) {
                                    return localization.passwordsDoNotMatch;
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 20),

                              // PASSWORD HINT
                              _buildPasswordHint(context),

                              const SizedBox(height: 32),

                              // CHANGE PASSWORD BUTTON
                              BlocBuilder<ProfileCubit, ProfileState>(
                                buildWhen: (previous, current) =>
                                    previous.changePassword.isLoading !=
                                    current.changePassword.isLoading,
                                builder: (context, state) {
                                  return AppGradientButton(
                                    text: state.changePassword.isLoading
                                        ? localization.changingPassword
                                        : localization.changePassword,
                                    onPressed: state.changePassword.isLoading
                                        ? null
                                        : _onChangePassword,
                                  );
                                },
                              ),

                              const SizedBox(height: 24),
                            ],
                          );
                        },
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

  // ==================== PASSWORD FIELD ====================

  Widget _buildPasswordField(
    BuildContext context, {
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required bool isLoading,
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
          enabled: !isLoading,
          obscureText: obscureText,
          validator: validator,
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
              onPressed: isLoading ? null : onToggleVisibility,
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

  // ==================== PASSWORD HINT ====================

  Widget _buildPasswordHint(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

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
              localization.passwordHint,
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
