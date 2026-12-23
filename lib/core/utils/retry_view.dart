import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:flutter/material.dart';

class RetryView extends StatelessWidget {
  final String buttonText;
  final VoidCallback onRetry;
  final IconData icon;

  const RetryView({
    super.key,
    required this.buttonText,
    required this.onRetry,
    this.icon = Icons.wifi_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colors.error),
            const SizedBox(height: 20),
            Text(
              localization.somethingWentWrong,
              textAlign: TextAlign.center,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s16,
                fontWeight: AppStyles.bold,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}
