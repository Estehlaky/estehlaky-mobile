import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SecurityPrivacyShimmer extends StatelessWidget {
  const SecurityPrivacyShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.outline,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                children: [
                  _buildConfirmEmailCard(),
                  const SizedBox(height: 16),
                  _buildTwoFactorCard(),
                  const SizedBox(height: 16),
                  _buildDevicesCard(),
                  const SizedBox(height: 16),
                  _buildThemeCard(),
                  const SizedBox(height: 16),
                  _buildLanguageCard(),
                  const SizedBox(height: 18),
                  _buildPrivacyFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== HEADER ====================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 190,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _placeholder(width: 35, height: 35, radius: 10),
          const Spacer(),
          _placeholder(width: 190, height: 22),
          const SizedBox(height: 10),
          _placeholder(width: 240, height: 12),
        ],
      ),
    );
  }

  // ==================== CONFIRM EMAIL ====================

  Widget _buildConfirmEmailCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowWithIcon(firstWidth: 145, secondWidth: 85),
          const SizedBox(height: 14),
          _placeholder(width: double.infinity, height: 13),
          const SizedBox(height: 10),
          _placeholder(width: 190, height: 13),
          const SizedBox(height: 18),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _placeholder(width: 125, height: 36, radius: 12),
          ),
        ],
      ),
    );
  }

  // ==================== TWO FACTOR ====================

  Widget _buildTwoFactorCard() {
    return _card(
      child: Column(
        children: [
          _rowWithIcon(firstWidth: 155, secondWidth: 55, showTrailing: true),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 62),
              child: _placeholder(width: 190, height: 11),
            ),
          ),
          const SizedBox(height: 12),
          _placeholder(width: double.infinity, height: 65, radius: 12),
        ],
      ),
    );
  }

  // ==================== DEVICES ====================

  Widget _buildDevicesCard() {
    return _card(
      child: _rowWithIcon(firstWidth: 135, secondWidth: 65, showArrow: true),
    );
  }

  // ==================== THEME ====================

  Widget _buildThemeCard() {
    return _card(
      child: Row(
        children: [
          _iconPlaceholder(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _placeholder(width: 65, height: 15),
                const SizedBox(height: 9),
                _placeholder(width: 115, height: 11),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _placeholder(width: 36, height: 36, radius: 12),
          const SizedBox(width: 8),
          _placeholder(width: 96, height: 38, radius: 20),
        ],
      ),
    );
  }

  // ==================== LANGUAGE ====================

  Widget _buildLanguageCard() {
    return _card(
      child: Row(
        children: [
          _iconPlaceholder(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _placeholder(width: 75, height: 15),
                const SizedBox(height: 9),
                _placeholder(width: 120, height: 11),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _placeholder(width: 105, height: 40, radius: 12),
        ],
      ),
    );
  }

  // ==================== PRIVACY FOOTER ====================

  Widget _buildPrivacyFooter() {
    return Container(
      width: double.infinity,
      height: 95,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _placeholder(width: 28, height: 28, radius: 8),
          const SizedBox(width: 14),
          Container(width: 1.5, height: 55, color: Colors.white),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _placeholder(width: 145, height: 14),
                const SizedBox(height: 9),
                _placeholder(width: double.infinity, height: 11),
                const SizedBox(height: 6),
                _placeholder(width: 160, height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== REUSABLE WIDGETS ====================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }

  Widget _rowWithIcon({
    required double firstWidth,
    required double secondWidth,
    bool showTrailing = false,
    bool showArrow = false,
  }) {
    return Row(
      children: [
        _iconPlaceholder(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _placeholder(width: firstWidth, height: 15),
              const SizedBox(height: 8),
              _placeholder(width: secondWidth, height: 11),
            ],
          ),
        ),
        if (showTrailing) _placeholder(width: 52, height: 30, radius: 20),
        if (showArrow) _placeholder(width: 17, height: 17, radius: 5),
      ],
    );
  }

  Widget _iconPlaceholder() {
    return _placeholder(width: 48, height: 48, radius: 14);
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
