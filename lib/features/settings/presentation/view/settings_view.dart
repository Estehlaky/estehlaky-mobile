import 'dart:io';

import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _name = '';
  String _email = '';
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await getIt<SessionService>().getUserData();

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
      _name = userData?.fullName ?? '';
      _email = userData?.email ?? '';
      _profileImage = image;
    });
  }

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
      body: LayoutBuilder(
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
                    _buildProfileCard(context, screenWidth),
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
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, double screenWidth) {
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
                  _name.isEmpty ? 'User' : _name,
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
                  _email,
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
                      await context.push(AppRoutes.profileView);

                      if (!mounted) return;

                      await _loadUserData();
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
}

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
