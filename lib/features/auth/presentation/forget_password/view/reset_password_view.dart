import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/l10n/api_error_localizer.dart';
import 'package:estehlaky/core/constant/app_images.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/core/utils/custom_text_field.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_state.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleForgetPassword() {
    final localization = AppLocalizations.of(context);
    final viewModel = context.read<ForgetPasswordViewModel>();
    final email = _emailController.text.trim();

    if (viewModel.state.isLoading) return;

    if (email.isEmpty) {
      AppSnackBar.showInfo(context, message: localization.pleaseFillAllFields);
      return;
    }

    viewModel.checkEmail(email);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<ForgetPasswordViewModel, ForgetPasswordState>(
      listenWhen: (previous, current) =>
          previous.step != current.step ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.isLoading) return;

        // Successful email request: navigate to OTP screen.
        if (state.operation == ForgetPasswordOperation.checkEmail &&
            state.step == ForgetPasswordStep.otp &&
            state.email != null) {
          final viewModel = context.read<ForgetPasswordViewModel>();

          context.push(AppRoutes.verifyOtpView, extra: viewModel);
          return;
        }

        // Email request failed.
        final errorCode = state.errorMessage;

        if (state.operation == ForgetPasswordOperation.checkEmail &&
            errorCode != null &&
            errorCode.isNotEmpty) {
          AppSnackBar.showError(
            context,
            message: ApiErrorLocalizer.getMessage(localization, errorCode),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Scaffold(
          appBar: AppBar(
            foregroundColor: colors.onPrimary,
            iconTheme: IconThemeData(color: colors.primary),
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

                final contentWidth = screenWidth > 600
                    ? 500.0
                    : double.infinity;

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: screenWidth < 360 ? 150 : 200,
                            height: screenWidth < 360 ? 100 : 125,
                            child: Image.asset(
                              AppImages.passwordReset,
                              fit: BoxFit.contain,
                            ),
                          ),

                          SizedBox(height: screenWidth < 600 ? 24 : 32),

                          Text(
                            localization.resetPassword,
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
                            localization.enterPhoneToReceiveOtp,
                            textAlign: TextAlign.center,
                            style: AppStyles.style(
                              locale: locale,
                              fontSize: AppStyles.s14,
                              fontWeight: AppStyles.bold,
                              color: colors.onSurfaceVariant,
                            ),
                          ),

                          SizedBox(height: screenWidth < 600 ? 32 : 40),

                          AbsorbPointer(
                            absorbing: isLoading,
                            child: CustomTextField(
                              controller: _emailController,
                              hintText: localization.enterEmail,
                              icon: Icons.email,
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ),

                          SizedBox(height: screenWidth < 600 ? 24 : 32),

                          AppGradientButton(
                            text: localization.sendCode,
                            onPressed: isLoading ? null : _handleForgetPassword,
                            isLoading: isLoading,
                          ),

                          SizedBox(height: screenWidth < 600 ? 24 : 32),

                          GestureDetector(
                            onTap: isLoading
                                ? null
                                : () => context.go(AppRoutes.login),
                            child: Text(
                              localization.backToLogin,
                              textAlign: TextAlign.center,
                              style: AppStyles.style(
                                locale: locale,
                                fontSize: AppStyles.s14,
                                fontWeight: AppStyles.bold,
                                color: colors.onSurface,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
