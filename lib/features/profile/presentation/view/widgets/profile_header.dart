import 'dart:io';
import 'dart:ui';

import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/ui/app_colors.dart';
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final File? profileImage;
  final VoidCallback? onPickImage;

  const ProfileHeader({
    super.key,
    required this.name,
    this.profileImage,
    this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF052D6D), Color(0xFF0B4A9C), Color(0xFF1A73C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(60)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B4A9C).withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(60)),
        child: Stack(
          children: [
            // BACKGROUND DECORATIONS
            Positioned(
              top: -80,
              right: -50,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withValues(alpha: 0.05),
                ),
              ),
            ),

            Positioned(
              bottom: -50,
              left: -70,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withValues(alpha: 0.045),
                ),
              ),
            ),

            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.white.withValues(alpha: 0.14),
                        AppColors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // HEADER CONTENT
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TOP BAR
                    Row(
                      children: [
                        ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Material(
                              color: AppColors.white.withValues(alpha: 0.14),
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: AppColors.white.withValues(
                                    alpha: 0.22,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => Navigator.maybePop(context),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: AppColors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: Text(
                            localization.editProfile,
                            textAlign: TextAlign.center,
                            style: AppStyles.style(
                              locale: locale,
                              fontSize: AppStyles.s18,
                              fontWeight: AppStyles.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),

                        const SizedBox(width: 42),
                      ],
                    ),

                    const SizedBox(height: 26),

                    // PROFILE IMAGE
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.12),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.7),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.16),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor: const Color(0xFFEAF1FC),
                            backgroundImage: profileImage != null
                                ? FileImage(profileImage!)
                                : null,
                            child: profileImage == null
                                ? const Icon(
                                    Icons.person_rounded,
                                    size: 54,
                                    color: Color(0xFF0B4A9C),
                                  )
                                : null,
                          ),
                        ),

                        Positioned(
                          right: 0,
                          bottom: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Material(
                              color: const Color(0xFFFCDC8B),
                              shape: const CircleBorder(
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                              child: InkWell(
                                onTap: onPickImage,
                                customBorder: const CircleBorder(),
                                child: const Padding(
                                  padding: EdgeInsets.all(8.5),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 16,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // USER NAME
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s22,
                        fontWeight: AppStyles.bold,
                        color: AppColors.white,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // SUBTITLE
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        localization.updatePersonalInformation,
                        textAlign: TextAlign.center,
                        style: AppStyles.style(
                          locale: locale,
                          fontSize: AppStyles.s16,
                          fontWeight: AppStyles.bold,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
