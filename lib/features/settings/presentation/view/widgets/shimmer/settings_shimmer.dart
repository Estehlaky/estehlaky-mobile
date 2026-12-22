import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SettingsShimmer extends StatelessWidget {
  const SettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 360;

        return Shimmer.fromColors(
          baseColor: colors.surfaceContainerHighest,
          highlightColor: colors.surface,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 16 : 20,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Column(
                  children: [
                    // PROFILE CARD SHIMMER
                    _buildProfileCard(isSmallScreen),

                    const SizedBox(height: 28),

                    // ALL SETTINGS ITEMS SHIMMER
                    ...List.generate(
                      6,
                      (index) => Column(
                        children: [
                          _buildSettingItem(isSmallScreen),
                          if (index != 5)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: Colors.white,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(bool isSmallScreen) {
    final avatarSize = isSmallScreen ? 64.0 : 80.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 14 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: isSmallScreen ? 10 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _placeholder(width: 140, height: 16),
                const SizedBox(height: 10),
                _placeholder(width: 180, height: 12),
                const SizedBox(height: 12),
                _placeholder(width: 100, height: 30, radius: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 6 : 10,
        vertical: isSmallScreen ? 16 : 20,
      ),
      child: Row(
        children: [
          _placeholder(
            width: isSmallScreen ? 21 : 24,
            height: isSmallScreen ? 21 : 24,
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(child: _placeholder(width: 160, height: 16)),
          _placeholder(width: 22, height: 22),
        ],
      ),
    );
  }

  Widget _placeholder({
    required double width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
