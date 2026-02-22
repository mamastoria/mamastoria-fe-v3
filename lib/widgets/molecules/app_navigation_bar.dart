import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/breakpoints_util.dart';
import 'package:mama_story_flutter/models/navigation/nav_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/providers/messages/unread_notification_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.navItemKeys,
  });

  final int currentIndex;
  final Function(int index, String location) onTap;
  final List<GlobalKey>? navItemKeys;

  @override
  Widget build(BuildContext context) {
    final isDesktop = BreakpointsUtil.of(context).is5XL;
    final t = AppLocalizations.of(context)!;

    final List<NavItem> navItems = [
      NavItem(title: t.navHome, icon: PhosphorIconsFill.house, path: const HomeRoute().location),
      NavItem(
        title: t.navCreateComic,
        icon: PhosphorIconsFill.magicWand,
        path: const CreateComicRoute().location,
      ),
      NavItem(title: t.navTopUp, icon: PhosphorIconsFill.wallet, path: const TopUpRoute().location),
      NavItem(
        title: t.navNotification,
        icon: PhosphorIconsFill.bellSimple,
        path: const NotificationRoute().location,
      ),
      NavItem(
        title: t.navProfile,
        icon: PhosphorIconsFill.userCircle,
        path: const ProfileRoute().location,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            offset: const Offset(0, -10),
            blurRadius: 20,
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: isDesktop
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            spacing: isDesktop ? AppSpacing.neighbor : 0,
            children: List.generate(
              navItems.length,
              (index) => _NavItemWidget(
                key: navItemKeys != null && index < navItemKeys!.length
                    ? navItemKeys![index]
                    : null,
                isActive: index == currentIndex,
                item: navItems[index],
                onNavigationPressed: () {
                  onTap(index, navItems[index].path!);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemWidget extends ConsumerStatefulWidget {
  const _NavItemWidget({
    super.key,
    required this.isActive,
    required this.item,
    this.onNavigationPressed,
  });

  final bool isActive;
  final NavItem item;

  final VoidCallback? onNavigationPressed;

  @override
  ConsumerState<_NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends ConsumerState<_NavItemWidget> with TickerProviderStateMixin {
  Color get color => widget.isActive ? AppColors.surface : AppColors.neutral;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = ref.watch(unreadNotificationCountProvider).value ?? 0;
    final isNotification = widget.item.path == const NotificationRoute().location;

    return GestureDetector(
      onTap: widget.onNavigationPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: widget.isActive ? theme.primaryColor : theme.primaryColor.withValues(alpha: 0),
          borderRadius: const BorderRadius.all(Radius.circular(32)),
        ),
        padding: widget.isActive
            ? const EdgeInsets.symmetric(vertical: 8, horizontal: 12)
            : const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        // AnimatedSize animates the child's size when its content appears/disappears
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              if (isNotification)
                Badge(
                  isLabelVisible: count > 0,
                  label: Text(
                    count > 99 ? '99+' : count.toString(),
                    style: const TextStyle(fontSize: 8, color: Colors.white),
                  ),
                  child: PhosphorIcon(widget.item.icon, size: 24, color: color),
                )
              else
                PhosphorIcon(widget.item.icon, size: 24, color: color),
              if (widget.isActive)
                Text(
                  widget.item.title ?? '',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
