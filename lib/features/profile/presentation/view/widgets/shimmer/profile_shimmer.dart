import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Shimmer.fromColors(
        baseColor: colors.onSurface.withValues(alpha: 0.12),
        highlightColor: colors.onSurface.withValues(alpha: 0.04),
        period: const Duration(milliseconds: 1400),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PERSONAL INFORMATION TITLE
                    _buildSectionTitle(),

                    const SizedBox(height: 18),

                    // PERSONAL INFORMATION CARD
                    _buildPersonalInfoCard(),

                    const SizedBox(height: 28),

                    // ACCOUNT SECURITY TITLE
                    _buildSectionTitle(),

                    const SizedBox(height: 18),

                    // CHANGE PASSWORD CARD
                    _buildChangePasswordCard(),

                    const SizedBox(height: 18),

                    // SECURITY HINT
                    _buildSecurityHint(),
                  ],
                ),
              ),

              // BOTTOM BUTTON
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HEADER ====================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF052D6D), Color(0xFF0B4A9C), Color(0xFF1A73C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(60)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            children: [
              // TOP BAR
              Row(
                children: [
                  _circle(width: 42, height: 42),
                  const Spacer(),
                  _line(width: 110, height: 18),
                  const Spacer(),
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
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7),
                        width: 1.8,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 48,
                      backgroundColor: Color(0xFFEAF1FC),
                    ),
                  ),

                  // CAMERA BUTTON
                  Positioned(
                    right: 0,
                    bottom: 2,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFCDC8B),
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // USER NAME
              _line(width: 145, height: 23),

              const SizedBox(height: 10),

              // SUBTITLE
              Container(
                width: 190,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== SECTION TITLE ====================

  Widget _buildSectionTitle() {
    return Row(
      children: [
        _roundedBox(width: 42, height: 42, radius: 12),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(width: 145, height: 16),

              const SizedBox(height: 7),

              _line(width: 195, height: 11),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== PERSONAL INFORMATION ====================

  Widget _buildPersonalInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildTextField(),
          _buildDivider(),
          _buildTextField(),
          _buildDivider(),
          _buildTextField(),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(width: 100, height: 14),

          const SizedBox(height: 9),

          Container(
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _circle(width: 20, height: 20),

                  const SizedBox(width: 12),

                  _line(width: 125, height: 13),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 0.7, color: Color(0xFFEDF1F7));
  }

  // ==================== CHANGE PASSWORD ====================

  Widget _buildChangePasswordCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          _roundedBox(width: 48, height: 48, radius: 13),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(width: 125, height: 15),

                const SizedBox(height: 8),

                _line(width: 170, height: 11),
              ],
            ),
          ),

          _circle(width: 16, height: 16),
        ],
      ),
    );
  }

  // ==================== SECURITY HINT ====================

  Widget _buildSecurityHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF063783),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _circle(width: 20, height: 20),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(width: 210, height: 12),

                const SizedBox(height: 7),

                _line(width: 155, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== BOTTOM BUTTON ====================

  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: _roundedBox(width: double.infinity, height: 53, radius: 15),
    );
  }

  // ==================== SHIMMER SHAPES ====================

  Widget _line({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _circle({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _roundedBox({
    required double width,
    required double height,
    required double radius,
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
