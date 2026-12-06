import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/app_providers.dart';
import '../theme/app_tokens.dart';
import 'app_pressable.dart';
import 'l10n_ext.dart';
import 'rotaflow_logo.dart';
import 'user_avatar_widget.dart';

/// Gaveta lateral oficial categorizada no Padrão SuperRap Benchmark.
class AppNavigationDrawer extends ConsumerWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final user = ref.watch(authSessionProvider);
    final tenant = ref.watch(tenantThemeConfigProvider);
    final activeTickets = ref.watch(activeTicketsCountProvider);

    void goToShellOrPush(String route, {bool isShell = true}) {
      unawaited(HapticFeedback.lightImpact());
      Navigator.of(context).pop();
      if (isShell) {
        context.go(route);
      } else {
        unawaited(context.push(route));
      }
    }

    return Drawer(
      backgroundColor: tokens.surface,
      width: 312,
      child: Column(
        children: [
          // Cabeçalho institucional Navy com Avatar
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.viewPaddingOf(context).top + 18,
              16,
              22,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF10243A),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const RotaFlowLogo(
                      variant: RotaFlowLogoVariant.light,
                      size: RotaFlowLogoSize.sm,
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: l10n.drawerCloseMenuLabel,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(
                        LucideIcons.x,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.of(context).pop();
                        unawaited(showAvatarPhotoPickerSheet(context, ref));
                      },
                      child: Semantics(
                        button: true,
                        label: l10n.changePhotoTitle,
                        child: const UserAvatarWidget(
                          size: 48,
                          backgroundColor: Color(0xFFF28C38),
                          foregroundColor: Color(0xFF10243A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? l10n.visitorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? l10n.visitorSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: const Color(0xFFCBD5E1)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Links principais
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              children: [
                _DrawerNavTile(
                  icon: LucideIcons.house,
                  label: l10n.navHome,
                  onTap: () => goToShellOrPush('/home'),
                ),
                _DrawerNavTile(
                  icon: LucideIcons.search,
                  label: l10n.drawerSearchTickets,
                  onTap: () => goToShellOrPush('/home'),
                ),
                _DrawerNavTile(
                  icon: LucideIcons.ticket,
                  label: l10n.drawerMyTrips,
                  badgeCount: activeTickets,
                  onTap: () => goToShellOrPush('/my-trips'),
                ),
                _DrawerNavTile(
                  icon: LucideIcons.circleHelp,
                  label: l10n.drawerHelpCenter,
                  onTap: () => goToShellOrPush('/help'),
                ),
                _DrawerNavTile(
                  icon: LucideIcons.user,
                  label: l10n.drawerMyAccount,
                  onTap: () => goToShellOrPush('/profile'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _DrawerNavTile(
                  icon: LucideIcons.messageCircle,
                  iconColor: tokens.success,
                  label: l10n.drawerWhatsappSupport,
                  onTap: () async {
                    Navigator.of(context).pop();
                    final uri = Uri.parse('https://wa.me/${tenant.supportWhatsapp}');
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                ),
              ],
            ),
          ),

          // Rodapé da gaveta
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.viewPaddingOf(context).bottom + 16,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tokens.hairline)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user != null)
                  AppButton(
                    label: l10n.drawerSignOut,
                    icon: LucideIcons.logOut,
                    variant: AppButtonVariant.ghost,
                    fullWidth: true,
                    onPressed: () async {
                      await ref.read(authSessionProvider.notifier).signOut();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        context.go('/login');
                      }
                    },
                  )
                else
                  AppButton(
                    label: l10n.drawerSignInOrCreate,
                    icon: LucideIcons.logIn,
                    variant: AppButtonVariant.primary,
                    fullWidth: true,
                    onPressed: () => goToShellOrPush('/login', isShell: false),
                  ),
                const SizedBox(height: 10),
                Text(
                  l10n.drawerFooterLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListTile(
      minTileHeight: 48,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.controlRadius),
      ),
      leading: Icon(icon, size: 20, color: iconColor ?? tokens.inkPrimary),
      title: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: tokens.accentCta,
                borderRadius: BorderRadius.circular(tokens.pillRadius),
              ),
              child: Text(
                '$badgeCount',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: tokens.onAccentCta,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          Icon(LucideIcons.chevronRight, size: 16, color: tokens.inkMuted),
        ],
      ),
      onTap: onTap,
    );
  }
}
