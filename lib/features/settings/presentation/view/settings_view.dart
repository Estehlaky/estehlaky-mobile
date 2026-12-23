import 'dart:io';

import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/api_error_localizer.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/core/utils/retry_view.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/shimmer/settings_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// ==================== SETTINGS VIEW ====================

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  // ==================== LOAD PROFILE IMAGE ====================

  Future<void> _loadProfileImage() async {
    try {
      final imagePath = await getIt<SecureStorageService>().get(
        'profile_image_path',
      );

      File? image;

      if (imagePath.isNotEmpty) {
        final file = File(imagePath);

        if (await file.exists()) {
          image = file;
        }
      }

      if (!mounted) return;

      setState(() {
        _profileImage = image;
      });
    } catch (e) {
      debugPrint('Failed to load profile image: $e');
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    final items = [
      _SettingItemData(
        title: localization.manageHomesAndMeters,
        icon: Icons.home_outlined,
        onTap: () {},
      ),
      _SettingItemData(
        title: localization.notificationsAndAlerts,
        icon: Icons.notifications_none_outlined,
        onTap: () {},
      ),
      _SettingItemData(
        title: localization.subscriptions,
        icon: Icons.receipt_long_outlined,
        onTap: () {},
      ),
      _SettingItemData(
        title: localization.securityAndPrivacy,
        icon: Icons.verified_user_outlined,
        onTap: () {
          context.push(AppRoutes.securityPrivacy);
        },
      ),
      _SettingItemData(
        title: localization.helpAndSupport,
        icon: Icons.help_outline,
        onTap: () {},
      ),
      _SettingItemData(
        title: localization.aboutApp,
        icon: Icons.info_outline,
        onTap: () {},
      ),
      _SettingItemData(
        title: localization.logout,
        icon: Icons.logout,
        onTap: () => _showLogoutConfirmation(context),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          localization.settings,
          style: AppStyles.style(
            locale: locale,
            fontSize: AppStyles.s20,
            fontWeight: AppStyles.bold,
            color: colors.onSurface,
          ),
        ),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, profileState) {
          final profile = profileState.getProfile.data;
          final isLoading = profileState.getProfile.isLoading;

          if (isLoading && profile == null) {
            return const SettingsShimmer();
          }

          if (profileState.getProfile.errorMessage != null && profile == null) {
            return RetryView(
              buttonText: localization.retry,
              onRetry: () {
                context.read<ProfileCubit>().getProfile();
              },
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;

              final horizontalPadding = screenWidth < 360
                  ? 16.0
                  : screenWidth < 600
                  ? 20.0
                  : 32.0;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 650),
                    child: Column(
                      children: [
                        _buildProfileCard(
                          context,
                          screenWidth,
                          name: profile?.fullName ?? '',
                          email: profile?.email ?? '',
                        ),
                        const SizedBox(height: 28),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            thickness: 1,
                            color: colors.outline,
                          ),
                          itemBuilder: (context, index) {
                            return _SettingTile(
                              item: items[index],
                              screenWidth: screenWidth,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ==================== PROFILE CARD ====================

  Widget _buildProfileCard(
    BuildContext context,
    double screenWidth, {
    required String name,
    required String email,
  }) {
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    final isSmallScreen = screenWidth < 360;
    final avatarSize = isSmallScreen ? 64.0 : 80.0;
    final spacing = isSmallScreen ? 10.0 : 16.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 14 : 18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.85),
                width: 2.5,
              ),
              gradient: _profileImage == null
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFB5CAF0), Color(0xFF7B9AD6)],
                    )
                  : null,
              image: _profileImage != null
                  ? DecorationImage(
                      image: FileImage(_profileImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _profileImage == null
                ? Icon(
                    Icons.person,
                    size: avatarSize * 0.6,
                    color: colors.onPrimaryContainer,
                  )
                : null,
          ),
          SizedBox(width: spacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? localization.user : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.style(
                    locale: locale,
                    fontSize: isSmallScreen
                        ? AppStyles.s16_4789
                        : AppStyles.s20,
                    fontWeight: AppStyles.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.style(
                    locale: locale,
                    fontSize: AppStyles.s13,
                    fontWeight: AppStyles.medium,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () async {
                      final profileCubit = context.read<ProfileCubit>();

                      await context.push(AppRoutes.profileView);

                      if (!mounted) return;

                      profileCubit.getProfile();
                      await _loadProfileImage();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.outline.withValues(alpha: 0.4),
                      foregroundColor: colors.onSurface,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 12 : 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      localization.editProfile,
                      maxLines: 1,
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s13,
                        fontWeight: AppStyles.medium,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== LOGOUT CONFIRMATION ====================

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.onPrimary,
          icon: Icon(Icons.logout_rounded, color: colors.error, size: 32),
          title: Text(
            localization.logout,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s20,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),
          content: Text(
            localization.logoutConfirmation,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s16_4789,
              fontWeight: AppStyles.medium,
              color: colors.onSurfaceVariant,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(localization.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(localization.logout),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _performLogout();
  }

  // ==================== PERFORM LOGOUT ====================

  Future<void> _performLogout() async {
    final settingsCubit = context.read<SettingsCubit>();

    // Prevent duplicate logout requests.
    if (settingsCubit.state.logout.isLoading) return;

    await settingsCubit.logout();

    if (!mounted) return;

    final logoutState = settingsCubit.state.logout;

    if (logoutState.errorMessage == null) {
      context.go(AppRoutes.login);
      return;
    }

    final localization = AppLocalizations.of(context);

    AppSnackBar.showError(
      context,
      message: ApiErrorLocalizer.getMessage(
        localization,
        logoutState.errorMessage,
      ),
    );

    settingsCubit.resetLogoutState();
  }
}

// ==================== SETTING ITEM DATA ====================

class _SettingItemData {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _SettingItemData({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

// ==================== SETTING TILE ====================

class _SettingTile extends StatelessWidget {
  final _SettingItemData item;
  final double screenWidth;

  const _SettingTile({required this.item, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final colors = Theme.of(context).colorScheme;

    final isSmallScreen = screenWidth < 360;

    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 6 : 10,
          vertical: isSmallScreen ? 16 : 20,
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: colors.onSurface.withValues(alpha: 0.92),
              size: isSmallScreen ? 21 : 24,
            ),
            SizedBox(width: isSmallScreen ? 12 : 16),
            Expanded(
              child: Text(
                item.title,
                style: AppStyles.style(
                  locale: locale,
                  fontSize: isSmallScreen ? AppStyles.s13 : AppStyles.s16_4789,
                  fontWeight: AppStyles.bold,
                  color: colors.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: colors.onSurface.withValues(alpha: 0.85),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
