import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:estehlaky/core/ui/app_colors.dart';
import 'package:estehlaky/core/utils/app_snack_bar.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubit/devices_cubit.dart';
import '../cubit/devices_state.dart';

class DevicesView extends StatefulWidget {
  const DevicesView({super.key});

  @override
  State<DevicesView> createState() => _DevicesViewState();
}

class _DevicesViewState extends State<DevicesView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DevicesCubit>().getSessions();
    });
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    DeviceSessionEntity device,
  ) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutDeviceTitle),
        content: Text(l10n.signOutDeviceConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<DevicesCubit>().deleteSession(device.id);
    }
  }

  IconData _getDeviceIcon(String? userAgent) {
    final agent = userAgent?.toLowerCase() ?? '';

    if (agent.contains('android') ||
        agent.contains('iphone') ||
        agent.contains('ios')) {
      return Icons.smartphone_rounded;
    }

    if (agent.contains('windows') ||
        agent.contains('macintosh') ||
        agent.contains('linux')) {
      return Icons.laptop_mac_rounded;
    }

    if (agent.contains('postman')) {
      return Icons.api_rounded;
    }

    return Icons.devices_rounded;
  }

  String _getDeviceName(DeviceSessionEntity device, AppLocalizations l10n) {
    final agent = device.userAgent?.toLowerCase() ?? '';

    if (agent.contains('postman')) return l10n.postmanDevice;
    if (agent.contains('android')) return l10n.androidDevice;

    if (agent.contains('iphone') || agent.contains('ios')) {
      return l10n.iphoneDevice;
    }

    if (agent.contains('windows')) return l10n.windowsDevice;

    if (agent.contains('macintosh') || agent.contains('mac os')) {
      return l10n.macDevice;
    }

    if (agent.contains('linux')) return l10n.linuxDevice;
    if (agent.contains('dart')) return l10n.flutterDevice;

    return l10n.unknownDevice;
  }

  String _formatLastActive(DateTime date, AppLocalizations l10n) {
    final difference = DateTime.now().difference(date.toLocal());

    if (difference.inSeconds < 60) return l10n.justNow;

    if (difference.inMinutes < 60) {
      return l10n.minutesAgo(difference.inMinutes);
    }

    if (difference.inHours < 24) {
      return l10n.hoursAgo(difference.inHours);
    }

    if (difference.inDays < 7) {
      return l10n.daysAgo(difference.inDays);
    }

    return DateFormat.yMd(l10n.localeName).format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<DevicesCubit, DevicesState>(
      listenWhen: (previous, current) =>
          previous.deleteSession != current.deleteSession,
      listener: (context, state) {
        if (state.deleteSession.errorMessage != null) {
          AppSnackBar.showError(
            context,
            message: state.deleteSession.errorMessage ?? l10n.signOutFailed,
          );
        }

        if (state.deleteSession.data != null &&
            state.deleteSession.data!.success) {
          AppSnackBar.showSuccess(context, message: l10n.signOutSuccess);
          context.read<DevicesCubit>().resetDeleteSessionState();
        }
      },
      builder: (context, state) {
        final sessions = state.sessions.data ?? [];

        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.devicesTitle,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s19,
                fontWeight: AppStyles.bold,
                color: colors.onSurface,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: state.sessions.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.sessions.errorMessage != null
                ? _buildErrorState(context, state)
                : sessions.isEmpty
                ? _buildEmptyState(context)
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Text(
                            l10n.activeSessions,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            l10n.sessionsCount(sessions.length),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ...sessions.map(
                        (session) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildDeviceCard(
                            context,
                            session,
                            state.deleteSession.isLoading,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildInfoBanner(context),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.devices_rounded, size: 42, color: AppColors.white),
          const SizedBox(height: 12),
          Text(
            l10n.manageDevices,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s18,
              fontWeight: AppStyles.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.manageDevicesDescription,
            textAlign: TextAlign.center,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s14,
              fontWeight: AppStyles.bold,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(
    BuildContext context,
    DeviceSessionEntity device,
    bool isDeleting,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  _getDeviceIcon(device.userAgent),
                  color: colors.onPrimary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getDeviceName(device, l10n),
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s13,
                        fontWeight: AppStyles.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      device.userAgent ?? l10n.unknownPlatform,
                      style: AppStyles.style(
                        locale: locale,
                        fontSize: AppStyles.s12,
                        fontWeight: AppStyles.bold,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: isDeleting
                    ? null
                    : () => _confirmSignOut(context, device),
                tooltip: l10n.signOut,
                icon: Icon(Icons.logout_rounded, color: colors.error),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: colors.outlineVariant),
          const SizedBox(height: 10),
          _buildInfoRow(
            context,
            Icons.access_time_rounded,
            l10n.lastActive,
            _formatLastActive(device.lastActiveAt, l10n),
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            Icons.location_on_outlined,
            l10n.ipAddress,
            device.ipAddress ?? l10n.unknown,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            context,
            Icons.calendar_today_outlined,
            l10n.started,
            DateFormat.yMd(l10n.localeName).format(device.startedAt.toLocal()),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context);

    return Row(
      children: [
        Icon(icon, size: 16, color: colors.onSurface),
        const SizedBox(width: 7),
        Text(
          label,

          style: AppStyles.style(
            locale: locale,
            fontSize: AppStyles.s13,
            fontWeight: AppStyles.bold,
            color: colors.onSurface,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.style(
              locale: locale,
              fontSize: AppStyles.s12,
              fontWeight: AppStyles.bold,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBanner(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.unfamiliarSessionWarning,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s13,
                fontWeight: AppStyles.bold,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, DevicesState state) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 55,
              color: colors.onSurface.withValues(alpha: .5),
            ),
            const SizedBox(height: 12),
            Text(
              state.sessions.errorMessage ?? l10n.failedToLoadSessions,
              textAlign: TextAlign.center,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s15,
                fontWeight: AppStyles.medium,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.read<DevicesCubit>().getSessions(),
              icon: Icon(Icons.refresh, color: colors.onPrimary),
              label: Text(
                l10n.tryAgain,
                style: AppStyles.style(
                  locale: locale,
                  fontSize: AppStyles.s16,
                  fontWeight: AppStyles.bold,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.devices_other_rounded,
              size: 65,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 18),
            Text(
              l10n.noActiveSessions,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s14,
                fontWeight: AppStyles.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noActiveSessionsDescription,
              textAlign: TextAlign.center,
              style: AppStyles.style(
                locale: locale,
                fontSize: AppStyles.s15,
                fontWeight: AppStyles.bold,
                color: colors.outlineVariant.withValues(alpha: .6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
