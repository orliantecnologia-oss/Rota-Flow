import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../providers/app_providers.dart';
import '../theme/app_motion.dart';
import '../theme/app_tokens.dart';
import '../utils/display_extensions.dart';
import 'app_navigation_drawer.dart';
import 'l10n_ext.dart';

/// Notificação disparada para rolar a aba ativa até o topo ao tocar novamente nela.
final shellScrollToTopTickProvider =
    NotifierProvider<ShellScrollToTopController, int>(
  ShellScrollToTopController.new,
);

class ShellScrollToTopController extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state++;
}

/// Shell responsivo oficial no Padrão SuperRap Benchmark:
/// - `< 600dp`: Footer Dock flutuante animado com badge vivo de passagens
/// - `>= 600dp`: NavigationRail sincronizado à esquerda
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelectBranch(WidgetRef ref, int index) {
    HapticFeedback.lightImpact();
    if (index == navigationShell.currentIndex) {
      ref.read(shellScrollToTopTickProvider.notifier).trigger();
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 600;
    final tokens = context.tokens;
    final l10n = context.l10n;
    final activeTickets = ref.watch(activeTicketsCountProvider);

    final destinations = [
      (icon: LucideIcons.house, label: l10n.navHome, badge: 0),
      (icon: LucideIcons.ticket, label: l10n.navTrips, badge: activeTickets),
      (icon: LucideIcons.circleHelp, label: l10n.navHelp, badge: 0),
      (icon: LucideIcons.user, label: l10n.navAccount, badge: 0),
    ];

    return Scaffold(
      backgroundColor: tokens.canvas,
      drawer: const AppNavigationDrawer(),
      body: isWide
          ? Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: (i) => _onSelectBranch(ref, i),
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: tokens.surface,
                    indicatorColor: tokens.accentCta.withValues(alpha: 0.16),
                    destinations: [
                      for (final d in destinations)
                        NavigationRailDestination(
                          icon: _NavBadgeIcon(
                            icon: d.icon,
                            badgeCount: d.badge,
                            isSelected: false,
                          ),
                          selectedIcon: _NavBadgeIcon(
                            icon: d.icon,
                            badgeCount: d.badge,
                            isSelected: true,
                          ),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                ),
                VerticalDivider(width: 1, color: tokens.hairline),
                Expanded(child: navigationShell),
              ],
            )
          : Stack(
              children: [
                Positioned.fill(child: navigationShell),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _FloatingFooterDock(
                    currentIndex: navigationShell.currentIndex,
                    destinations: destinations,
                    onSelect: (i) => _onSelectBranch(ref, i),
                  ),
                ),
              ],
            ),
    );
  }
}

class _FloatingFooterDock extends StatelessWidget {
  const _FloatingFooterDock({
    required this.currentIndex,
    required this.destinations,
    required this.onSelect,
  });

  final int currentIndex;
  final List<({IconData icon, String label, int badge})> destinations;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: bottomInset > 0 ? 6 : 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.surface.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: tokens.hairline),
                boxShadow: tokens.isDark
                    ? const [
                        BoxShadow(
                          color: Color(0x66000000),
                          offset: Offset(0, 10),
                          blurRadius: 24,
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: Color(0x220F172A),
                          offset: Offset(0, 10),
                          blurRadius: 28,
                          spreadRadius: -6,
                        ),
                      ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: _DockItem(
                          icon: destinations[i].icon,
                          label: destinations[i].label,
                          badgeCount: destinations[i].badge,
                          selected: i == currentIndex,
                          reduceMotion: reduceMotion,
                          onTap: () => onSelect(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.label,
    required this.badgeCount,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int badgeCount;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: badgeCount > 0 ? '$label ($badgeCount)' : label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52, minWidth: 48),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : AppMotion.micro,
              curve: AppMotion.easeOutStrong,
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
              decoration: BoxDecoration(
                color: selected
                    ? tokens.accent.withValues(alpha: tokens.isDark ? 0.16 : 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : AppMotion.micro,
                    curve: AppMotion.easeOutStrong,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: selected ? tokens.accentCta : Colors.transparent,
                      borderRadius: BorderRadius.circular(tokens.pillRadius),
                    ),
                    child: _NavBadgeIcon(
                      icon: icon,
                      badgeCount: badgeCount,
                      isSelected: selected,
                      overrideColor: selected
                          ? tokens.onAccentCta
                          : tokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility(
                        visible: false,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: selected ? tokens.accentText : tokens.inkMuted,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _NavBadgeIcon extends StatelessWidget {
  const _NavBadgeIcon({
    required this.icon,
    required this.badgeCount,
    required this.isSelected,
    this.overrideColor,
  });

  final IconData icon;
  final int badgeCount;
  final bool isSelected;
  final Color? overrideColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = overrideColor ??
        (isSelected ? tokens.accentText : tokens.inkMuted);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 18, color: color),
        if (badgeCount > 0)
          Positioned(
            right: -9,
            top: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected ? tokens.brandPrimary : tokens.accentCta,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? tokens.onBrandPrimary
                      : tokens.onAccentCta,
                ).tabular,
              ),
            ),
          ),
      ],
    );
  }
}
