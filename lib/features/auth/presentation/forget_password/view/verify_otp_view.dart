import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/l10n/api_error_localizer.dart';
import 'package:estehlaky/core/constant/app_images.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_state.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/widgets/otp_pin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class VerifyOtpView extends StatefulWidget {
  final String phoneNumber;

  const VerifyOtpView({super.key, required this.phoneNumber});

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  String _otpCode = '';

  void _verifyOtp() {
    final localization = AppLocalizations.of(context);
    final viewModel = context.read<ForgetPasswordViewModel>();

    if (viewModel.state.isLoading) return;

    if (_otpCode.length != 6) {
      AppSnackBar.showInfo(context, message: localization.enterCompleteOtp);
      return;
    }

    viewModel.onOtpChanged(_otpCode);

    context.push(AppRoutes.newPassword, extra: viewModel);
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<ForgetPasswordViewModel, ForgetPasswordState>(
      listenWhen: (previous, current) =>
          previous.isLoading &&
          !current.isLoading &&
          current.operation == ForgetPasswordOperation.resendOtp,
      listener: (context, state) {
        final errorCode = state.errorMessage;

        if (errorCode != null && errorCode.isNotEmpty) {
          AppSnackBar.showError(
            context,
            message: ApiErrorLocalizer.getMessage(localization, errorCode),
          );
        } else {
          AppSnackBar.showInfo(
            context,
            message: localization.otpResentSuccessfully,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            appBar: AppBar(
              foregroundColor: colors.onPrimary,
              iconTheme: IconThemeData(color: colors.primary),
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final screenWidth = constraints.maxWidth;
                  final screenHeight = constraints.maxHeight;

                  final isSmallScreen = screenWidth < 360;
                  final isTablet = screenWidth >= 600;
                  final isCompactHeight = screenHeight < 700;

                  final horizontalPadding = isSmallScreen
                      ? 18.0
                      : isTablet
                      ? 32.0
                      : 24.0;

                  final contentMaxWidth = isTablet ? 460.0 : 420.0;

                  final illustrationSize = (screenWidth * 0.32).clamp(
                    100.0,
                    145.0,
                  );

                  final topSpacing = (screenHeight * 0.045).clamp(20.0, 48.0);

                  final sectionSpacing = isCompactHeight ? 18.0 : 28.0;

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: contentMaxWidth),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: topSpacing),

                            SizedBox(
                              width: illustrationSize * 1.25,
                              height: illustrationSize,
                              child: Image.asset(
                                AppImages.phoneVerification,
                                fit: BoxFit.contain,
                              ),
                            ),

                            SizedBox(height: sectionSpacing),

                            Text(
                              localization.verifyPhoneNumber,
                              textAlign: TextAlign.center,
                              style: AppStyles.style(
                                locale: locale,
                                fontSize: isSmallScreen
                                    ? AppStyles.s24
                                    : AppStyles.s28,
                                fontWeight: AppStyles.extraBold,
                                color: colors.onSurface,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              '${localization.enterCodeSentTo}\n${widget.phoneNumber}',
                              textAlign: TextAlign.center,
                              style: AppStyles.style(
                                locale: locale,
                                fontSize: AppStyles.s14,
                                fontWeight: AppStyles.bold,
                                color: colors.onSurfaceVariant,
                              ),
                            ),

                            SizedBox(height: sectionSpacing),

                            AbsorbPointer(
                              absorbing: isLoading,
                              child: OtpPin(
                                onChanged: (otp) {
                                  _otpCode = otp;
                                },
                                onCompleted: (otp) {
                                  _otpCode = otp;
                                },
                              ),
                            ),

                            const SizedBox(height: 12),

                            TextButton(
                              onPressed: state.canResend && !isLoading
                                  ? () {
                                      context
                                          .read<ForgetPasswordViewModel>()
                                          .resendOtp();
                                    }
                                  : null,
                              child: Text(
                                state.canResend
                                    ? localization.resendCodeWithTimer('00:00')
                                    : localization.resendCodeWithTimer(
                                        '00:${state.remainingSeconds.toString().padLeft(2, '0')}',
                                      ),
                                style: AppStyles.style(
                                  locale: locale,
                                  fontSize: AppStyles.s14,
                                  fontWeight: AppStyles.bold,
                                  color: state.canResend && !isLoading
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),

                            SizedBox(height: sectionSpacing),

                            AppGradientButton(
                              text: localization.verify,
                              onPressed: isLoading ? null : _verifyOtp,
                              isLoading: isLoading,
                            ),

                            const SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () => context.pop(),
                                style: TextButton.styleFrom(
                                  backgroundColor: colors.onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                child: Text(
                                  localization.back,
                                  style: AppStyles.style(
                                    locale: locale,
                                    fontSize: AppStyles.s16,
                                    fontWeight: AppStyles.bold,
                                    color: colors.onSurface,
                                  ),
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
          ),
        );
      },
    );
  }
}
