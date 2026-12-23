import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/l10n/api_error_localizer.dart';
import 'package:estehlaky/core/constant/app_images.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/widgets/otp_pin.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/two_factor_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/two_factor_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TwoFactorView extends StatefulWidget {
  final String? email;
  final String? phone;
  final String challengeId;

  const TwoFactorView({
    super.key,
    required this.email,
    required this.phone,
    required this.challengeId,
  });

  @override
  State<TwoFactorView> createState() => _TwoFactorViewState();
}

class _TwoFactorViewState extends State<TwoFactorView> {
  String _verificationMethod = 'email';
  String _otp = '';

  @override
  void initState() {
    super.initState();

    _verificationMethod = widget.email != null && widget.email!.isNotEmpty
        ? 'email'
        : 'sms';
  }

  void _verifyOtp() {
    if (context.read<TwoFactorCubit>().state.verification.isLoading) {
      return;
    }

    final l10n = AppLocalizations.of(context);

    if (_otp.length != 6) {
      AppSnackBar.showInfo(context, message: l10n.incompleteVerificationCode);
      return;
    }

    context.read<TwoFactorCubit>().verifyTwoFactor(
      email: _verificationMethod == 'email' ? widget.email : null,
      phone: _verificationMethod == 'sms' ? widget.phone : null,
      twoFactorCode: _otp,
      challengeId: widget.challengeId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<TwoFactorCubit, TwoFactorState>(
      listenWhen: (previous, current) =>
          previous.verification != current.verification,
      listener: (context, state) {
        final verification = state.verification;

        if (verification.isLoading) return;

        final errorCode = verification.errorMessage;

        if (errorCode != null && errorCode.isNotEmpty) {
          AppSnackBar.showError(
            context,
            message: ApiErrorLocalizer.getMessage(l10n, errorCode),
          );
          return;
        }

        final response = verification.data;

        if (response == null) return;

        if (response.success) {
          context.go(AppRoutes.home);
        } else {
          AppSnackBar.showError(context, message: l10n.apiGeneralError);
        }
      },
      builder: (context, state) {
        final isLoading = state.verification.isLoading;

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
                              l10n.twoFactorTitle,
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
                              l10n.twoFactorDescription,
                              textAlign: TextAlign.center,
                              style: AppStyles.style(
                                locale: locale,
                                fontSize: AppStyles.s14,
                                fontWeight: AppStyles.bold,
                                color: colors.onSurfaceVariant,
                              ),
                            ),

                            SizedBox(height: sectionSpacing),

                            _buildVerificationMethods(
                              locale: locale,
                              colors: colors,
                              enabled: !isLoading,
                            ),

                            SizedBox(height: sectionSpacing),

                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.enterVerificationCode,
                                style: AppStyles.style(
                                  locale: locale,
                                  fontSize: AppStyles.s16,
                                  fontWeight: AppStyles.bold,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            AbsorbPointer(
                              absorbing: isLoading,
                              child: OtpPin(
                                key: ValueKey(_verificationMethod),
                                onChanged: (otp) {
                                  _otp = otp;
                                },
                                onCompleted: (otp) {
                                  _otp = otp;
                                },
                              ),
                            ),

                            SizedBox(height: sectionSpacing),

                            AppGradientButton(
                              text: l10n.verifyAndContinue,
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
                                  l10n.back,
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

  Widget _buildVerificationMethods({
    required Locale locale,
    required ColorScheme colors,
    required bool enabled,
  }) {
    final l10n = AppLocalizations.of(context);

    final hasEmail = widget.email != null && widget.email!.isNotEmpty;
    final hasPhone = widget.phone != null && widget.phone!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.verificationMethod,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s16,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),

          const SizedBox(height: 12),

          RadioGroup<String>(
            groupValue: _verificationMethod,
            onChanged: (newValue) {
              if (!enabled || newValue == null) return;

              setState(() {
                _verificationMethod = newValue;
                _otp = '';
              });
            },
            child: Column(
              children: [
                if (hasEmail)
                  _buildMethodTile(
                    value: 'email',
                    title: l10n.email,
                    subtitle: widget.email!,
                    icon: Icons.email_outlined,
                    locale: locale,
                    colors: colors,
                    enabled: enabled,
                  ),

                if (hasEmail && hasPhone) Divider(color: colors.outlineVariant),

                if (hasPhone)
                  _buildMethodTile(
                    value: 'sms',
                    title: l10n.sms,
                    subtitle: widget.phone!,
                    icon: Icons.sms_outlined,
                    locale: locale,
                    colors: colors,
                    enabled: enabled,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTile({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Locale locale,
    required ColorScheme colors,
    required bool enabled,
  }) {
    return InkWell(
      onTap: !enabled
          ? null
          : () {
              setState(() {
                _verificationMethod = value;
                _otp = '';
              });
            },
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colors.primary),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppStyles.style(
                      locale: locale,
                      fontSize: AppStyles.s14,
                      fontWeight: AppStyles.bold,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.style(
                      locale: locale,
                      fontSize: AppStyles.s12,
                      fontWeight: AppStyles.medium,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            Radio<String>(value: value, activeColor: colors.primary),
          ],
        ),
      ),
    );
  }
}
