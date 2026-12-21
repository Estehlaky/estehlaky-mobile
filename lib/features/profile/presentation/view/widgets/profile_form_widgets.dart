import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/ui/app_colors.dart';
import 'package:flutter/material.dart';

class ProfileFormWidgets {
  static const Color primaryDarkBlue = Color(0xFF063783);

  static Widget buildSectionTitle(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.white, size: 21),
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
                  fontSize: AppStyles.s16,
                  fontWeight: AppStyles.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                subtitle,
                style: AppStyles.style(
                  locale: locale,
                  fontSize: AppStyles.s11,
                  fontWeight: AppStyles.bold,
                  color: colors.onSurface.withValues(alpha: .8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget buildProfileCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: colors.onPrimary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryDarkBlue.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  static Widget buildTextField(
    BuildContext context, {
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s13,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            maxLines: maxLines,
            readOnly: readOnly,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s13,
              fontWeight: AppStyles.medium,
              color: colors.onSurface,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s13,
                fontWeight: AppStyles.bold,
                color: colors.onSurface,
              ),
              prefixIcon: Icon(icon, color: colors.primary, size: 20),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: colors.onSurface),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: colors.primary, width: 1.3),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: colors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildDivider() {
    return const Divider(height: 1, thickness: 0.7, color: Color(0xFFEDF1F7));
  }

  static Widget buildSecurityHint(BuildContext context) {
    final locale = Localizations.localeOf(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryDarkBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.white, size: 20),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              'Your account information is private and securely stored.',
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s12,
                fontWeight: AppStyles.bold,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildBottomButton({
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 53,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryDarkBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 23,
                  width: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline_rounded, size: 20),

                    SizedBox(width: 9),

                    Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  static Widget buildChangePasswordCard(
    BuildContext context, {
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: primaryDarkBlue.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: colors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Change Password',
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s14,
                        fontWeight: AppStyles.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Update your account password',
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s11,
                        fontWeight: AppStyles.medium,
                        color: colors.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
