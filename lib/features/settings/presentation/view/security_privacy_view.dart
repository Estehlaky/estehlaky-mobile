import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/ui/theme_cubit.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_user_model.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/confirm_email_card.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/disable_two_factor_view.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/security_header.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/switcher_preview_view.dart';
import 'package:estehlaky/shared/theme_settings/language_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SecurityPrivacyView extends StatefulWidget {
  const SecurityPrivacyView({super.key});

  @override
  State<SecurityPrivacyView> createState() => _SecurityPrivacyViewState();
}

class _SecurityPrivacyViewState extends State<SecurityPrivacyView> {
  static const Color _primaryDarkBlue = Color(0xFF063783);

  LoginUserModel? user;

  @override
  void initState() {
    super.initState();

    _loadUserData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<SettingsCubit>().checkEmailVerificationStatus();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<SettingsCubit>().checkEmailVerificationStatus();
      context.read<SettingsCubit>().loadTwoFactorStatus();
    });
  }

  Future<void> _loadUserData() async {
    final userData = await getIt<SessionService>().getUserData();

    if (!mounted) return;

    setState(() {
      user = userData;
    });
  }

  Future<void> _showDisableTwoFactorDialog() async {
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return DisableTwoFactorDialog(
          onCancel: () {
            Navigator.of(dialogContext).pop();
          },
          onConfirm: (password) {
            Navigator.of(dialogContext).pop(password);
          },
        );
      },
    );

    if (!mounted || password == null || password.isEmpty) return;

    context.read<SettingsCubit>().disableTwoFactor(password);
  }

  void _openDevicesView() {
    context.push(AppRoutes.devices);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SecurityHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                children: [
                  ConfirmEmailCard(email: user?.email ?? ''),
                  const SizedBox(height: 16),
                  _buildTwoFactorCard(),
                  const SizedBox(height: 16),
                  _buildDevicesCard(),
                  const SizedBox(height: 16),
                  _buildThemeCard(),
                  const SizedBox(height: 16),
                  _buildLanguageCard(),
                  const SizedBox(height: 18),
                  _buildPrivacyFooterBanner(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwoFactorCard() {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) {
        return previous.enableTwoFactor != current.enableTwoFactor ||
            previous.disableTwoFactor != current.disableTwoFactor;
      },
      listener: (context, state) {
        final enableState = state.enableTwoFactor;
        final disableState = state.disableTwoFactor;

        if (enableState.errorMessage != null) {
          AppSnackBar.showError(context, message: enableState.errorMessage!);

          context.read<SettingsCubit>().resetTwoFactorState();
          return;
        }

        if (disableState.errorMessage != null) {
          AppSnackBar.showError(context, message: disableState.errorMessage!);

          context.read<SettingsCubit>().resetTwoFactorState();
          return;
        }

        if (enableState.data?.success == true) {
          AppSnackBar.showSuccess(context, message: enableState.data!.message);

          context.read<SettingsCubit>().resetTwoFactorState();
          return;
        }

        if (disableState.data?.success == true) {
          AppSnackBar.showSuccess(context, message: disableState.data!.message);

          context.read<SettingsCubit>().resetTwoFactorState();
        }
      },
      builder: (context, state) {
        final isLoading =
            state.twoFactorStatus.isLoading ||
            state.enableTwoFactor.isLoading ||
            state.disableTwoFactor.isLoading;

        // Cubit is the single source of truth.
        final isEnabled = state.twoFactorStatus.data ?? false;

        return SectionCard(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const LeadingIconBox(icon: Icons.security_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localization.twoFactorAuthentication,
                          style: AppStyles.style(
                            locale: locale,
                            fontSize: AppStyles.s16,
                            fontWeight: AppStyles.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          localization.twoFactorDescription,
                          style: AppStyles.style(
                            locale: locale,
                            fontSize: AppStyles.s12,
                            fontWeight: AppStyles.bold,
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isLoading)
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  else
                    _CustomToggleSwitch(
                      value: isEnabled,
                      onChanged: (value) {
                        if (value) {
                          context.read<SettingsCubit>().enableTwoFactor();
                        } else {
                          _showDisableTwoFactorDialog();
                        }
                      },
                    ),
                ],
              ),
              if (isEnabled) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: colors.primary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localization.twoFactorInfo,
                          style: AppStyles.style(
                            locale: locale,
                            fontSize: AppStyles.s13,
                            fontWeight: AppStyles.medium,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDevicesCard() {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return SectionCard(
      child: InkWell(
        onTap: _openDevicesView,
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            const LeadingIconBox(icon: Icons.devices_rounded),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localization.devicesTitle,
                    style: AppStyles.style(
                      locale: locale,
                      fontSize: AppStyles.s16,
                      fontWeight: AppStyles.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localization.manageDevicesSubtitle,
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
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard() {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        final isDark = themeMode == ThemeMode.dark;
        final isSystem = themeMode == ThemeMode.system;

        return SectionCard(
          child: Row(
            children: [
              const LeadingIconBox(icon: Icons.palette_rounded),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.theme,
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s16_4789,
                        fontWeight: AppStyles.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localization.choosePreferredTheme,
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
              GestureDetector(
                onTap: () {
                  context.read<ThemeCubit>().setThemeMode(ThemeMode.system);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isSystem ? colors.primary : const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.settings_suggest_rounded,
                    size: 19,
                    color: isSystem ? colors.surface : const Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              NeumorphicThemeSwitch(
                width: 96,
                height: 38,
                value: isDark,
                onChanged: (isDark) {
                  context.read<ThemeCubit>().toggleTheme(isDark);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageCard() {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return SectionCard(
      child: Row(
        children: [
          const LeadingIconBox(icon: Icons.language_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.language,
                  style: AppStyles.style(
                    locale: locale,
                    fontSize: AppStyles.s16_4789,
                    fontWeight: AppStyles.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  localization.selectAppLanguage,
                  style: AppStyles.style(
                    locale: locale,
                    fontSize: AppStyles.s13,
                    fontWeight: AppStyles.bold,
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BlocBuilder<LanguageCubit, Locale>(
            builder: (context, locale) {
              final selectedLanguage = locale.languageCode;

              return PopupMenuButton<String>(
                onSelected: (value) {
                  context.read<LanguageCubit>().changeLanguage(value);
                },
                color: colors.surface,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'ar',
                    child: Text('🇪🇬  العربية'),
                  ),
                  const PopupMenuItem(
                    value: 'en',
                    child: Text('🇬🇧  English'),
                  ),
                ],
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.language_rounded,
                        color: colors.onSurface,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        selectedLanguage == 'ar' ? 'العربية' : 'English',
                        style: AppStyles.style(
                          locale: locale,
                          fontSize: AppStyles.s13,
                          fontWeight: AppStyles.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: colors.onSurface,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyFooterBanner() {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: colors.onPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            const Icon(
              Icons.verified_user_rounded,
              color: _primaryDarkBlue,
              size: 28,
            ),
            const SizedBox(width: 14),
            Container(width: 1.5, color: const Color(0xFFB7CEF2)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localization.privacyPriority,
                    style: AppStyles.style(
                      locale: locale,
                      fontSize: AppStyles.s14_8571,
                      fontWeight: AppStyles.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    localization.privacyDescription,
                    style: AppStyles.style(
                      locale: locale,
                      fontSize: AppStyles.s13_2203,
                      fontWeight: AppStyles.bold,
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;

  const SectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A2458).withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class LeadingIconBox extends StatelessWidget {
  final IconData icon;

  const LeadingIconBox({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colors.outline.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: colors.onSurface, size: 24),
    );
  }
}

class _CustomToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CustomToggleSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? const Color(0xFF0B57D0) : const Color(0xFFCBD5E1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
