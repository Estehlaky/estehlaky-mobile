import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_styles.dart';
import 'package:flutter/material.dart';

class AppBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    Localizations.localeOf(context);
    return SafeArea(
      minimum: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.sizeOf(context).width;

          final horizontalMargin = screenWidth < 360 ? 6.0 : 10.0;
          final barHeight = screenWidth < 360 ? 56.0 : 60.0;
          final iconSize = screenWidth < 360 ? 21.0 : 24.0;
          final labelSize = screenWidth < 360 ? 10.0 : 12.0;

          return Container(
            height: barHeight,
            margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(90),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildItem(
                  context: context,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: localization.home,
                  index: 0,
                  iconSize: iconSize,
                  labelSize: labelSize,
                  colorScheme: colorScheme,
                ),
                _buildItem(
                  context: context,
                  icon: Icons.bar_chart_outlined,
                  selectedIcon: Icons.bar_chart_rounded,
                  label: localization.insights,
                  index: 1,
                  iconSize: iconSize,
                  labelSize: labelSize,
                  colorScheme: colorScheme,
                ),
                _buildItem(
                  context: context,
                  icon: Icons.notifications_none_rounded,
                  selectedIcon: Icons.notifications_rounded,
                  label: localization.alerts,
                  index: 2,
                  iconSize: iconSize,
                  labelSize: labelSize,
                  colorScheme: colorScheme,
                ),
                _buildItem(
                  context: context,
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings_rounded,
                  label: localization.settings,
                  index: 3,
                  iconSize: iconSize,
                  labelSize: labelSize,
                  colorScheme: colorScheme,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required double iconSize,
    required double labelSize,
    required ColorScheme colorScheme,
    required BuildContext context,
  }) {
    final isSelected = selectedIndex == index;
    AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    MediaQuery.sizeOf(context).width;
    return Expanded(
      child: InkWell(
        onTap: () => onItemSelected(index),
        borderRadius: BorderRadius.circular(30),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 55,
                height: 25,
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  isSelected ? selectedIcon : icon,
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                  size: iconSize,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppStyles.style(
                    locale: locale,
                    fontSize: labelSize,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),

                  // ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
