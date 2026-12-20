import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/ui/app_colors.dart';
import 'package:flutter/material.dart';

class DisableTwoFactorDialog extends StatefulWidget {
  final VoidCallback onCancel;
  final ValueChanged<String> onConfirm;

  const DisableTwoFactorDialog({
    super.key,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  State<DisableTwoFactorDialog> createState() => _DisableTwoFactorDialogState();
}

class _DisableTwoFactorDialogState extends State<DisableTwoFactorDialog> {
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _confirm() {
    final password = _passwordController.text.trim();

    if (password.isEmpty) return;

    widget.onConfirm(password);
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        localization.disableTwoFactorTitle,
        style: AppStyles.style(
          locale: locale,
          fontSize: AppStyles.s16,
          fontWeight: AppStyles.bold,
          color: colors.onSurface,
        ),
      ),
      content: TextField(
        controller: _passwordController,
        obscureText: !_isPasswordVisible,
        autofocus: true,
        decoration: InputDecoration(
          labelText: localization.currentPassword,
          labelStyle: AppStyles.style(
            locale: locale,
            fontSize: AppStyles.s16,
            fontWeight: AppStyles.bold,
            color: colors.onSurface,
          ),
          border: const OutlineInputBorder(),
          prefixIcon: Icon(Icons.lock_outline, color: colors.onSurfaceVariant),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
            icon: Icon(
              _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: Text(
            localization.cancel,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s14,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _confirm,
          child: Text(
            localization.confirm,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s14,
              fontWeight: AppStyles.bold,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}
