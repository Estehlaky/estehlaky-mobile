import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:estehlaky/features/settings/presentation/view/security_privacy_view.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/email_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConfirmEmailCard extends StatelessWidget {
  final String email;

  const ConfirmEmailCard({super.key, required this.email});

  Future<void> _handleRequestConfirmation(BuildContext context) async {
    final cubit = context.read<SettingsCubit>();

    await cubit.requestEmailConfirmation();

    if (!context.mounted) return;

    if (cubit.state.emailVerificationStatus.data == true) {
      _showMessage(context, 'Your email is already verified.');
      return;
    }

    final requestState = cubit.state.requestEmailConfirmation;
    final response = requestState.data;

    if (response == null || !response.success) {
      _showMessage(
        context,
        requestState.errorMessage ??
            response?.message ??
            AppLocalizations.of(context).failedToSendVerificationCode,
      );
      return;
    }

    final otp = await _showOtpDialog(context);

    if (!context.mounted || otp == null || otp.trim().isEmpty) {
      return;
    }

    await cubit.verifyEmail(otp.trim());

    if (!context.mounted) return;

    final verifyState = cubit.state.verifyEmail;
    final verifyResponse = verifyState.data;
    final isVerified = cubit.state.emailVerificationStatus.data == true;

    if (isVerified && verifyResponse != null && verifyResponse.success) {
      _showMessage(context, verifyResponse.message);
    } else {
      _showMessage(
        context,
        verifyState.errorMessage ??
            verifyResponse?.message ??
            AppLocalizations.of(context).emailVerificationFailed,
      );
    }
  }

  Future<String?> _showOtpDialog(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const EmailOtpDialog(),
    );
  }

  void _showMessage(BuildContext context, String message) {
    AppSnackBar.showInfo(context, message: message);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final isVerified = state.emailVerificationStatus.data == true;

        final isLoading =
            state.emailVerificationStatus.isLoading ||
            state.requestEmailConfirmation.isLoading ||
            state.verifyEmail.isLoading;
        return SectionCard(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LeadingIconBox(icon: Icons.email_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localization.confirmEmailTitle,
                          style: AppStyles.style(
                            locale: locale,
                            fontSize: AppStyles.s16_4789,
                            fontWeight: AppStyles.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          localization.confirmEmailDescription,
                          style: AppStyles.style(
                            locale: locale,
                            fontSize: AppStyles.s13,
                            fontWeight: AppStyles.bold,
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(isVerified),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, thickness: 1, color: colors.outline),
              ),
              Row(
                children: [
                  Icon(
                    Icons.mail_outline_rounded,
                    color: colors.primary,
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      email,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s13_5,
                        fontWeight: AppStyles.bold,
                        color: colors.onSurface,
                        // decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: (isVerified || isLoading)
                        ? null
                        : () => _handleRequestConfirmation(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.primary, width: 1.1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            localization.confirmEmailTitle,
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(bool isVerified) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: isVerified ? const Color(0xFFE7F7ED) : const Color(0xFFF7DCB7),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isVerified ? Icons.check_circle : Icons.warning_rounded,
        color: isVerified ? const Color(0xFF23A25D) : const Color(0xFFE69A24),
        size: 17,
      ),
    );
  }
}
