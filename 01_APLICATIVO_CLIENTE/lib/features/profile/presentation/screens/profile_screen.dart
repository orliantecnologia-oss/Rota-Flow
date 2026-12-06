import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/exports.dart';

final _appVersionProvider = FutureProvider<PackageInfo>((ref) async {
  try {
    return await PackageInfo.fromPlatform();
  } catch (_) {
    return PackageInfo(
      appName: 'RotaFlow',
      packageName: 'br.com.rotaflow.rotaflow_app',
      version: '1.0.0',
      buildNumber: '1',
    );
  }
});

/// Tela de conta do passageiro: foto de perfil (Câmera/Galeria), tema Claro/Escuro, dados e LGPD.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsapp(String phone) async {
    unawaited(HapticFeedback.lightImpact());
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent('Olá! Preciso de ajuda com minha conta RotaFlow.')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showPersonalDataSheet(PassengerAccount user) {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          final tokens = sheetCtx.tokens;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.personalDataMenu,
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _DataLine(label: l10n.fullNameHint, value: user.fullName),
                  const SizedBox(height: 10),
                  _DataLine(
                    label: l10n.cpfHint,
                    value: maskCpf(user.cpf),
                    tabular: true,
                  ),
                  const SizedBox(height: 10),
                  _DataLine(label: l10n.emailHint, value: user.email),
                  const SizedBox(height: 10),
                  _DataLine(
                    label: l10n.phoneHint,
                    value: formatPhoneBr(user.phone),
                    tabular: true,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(tokens.controlRadius),
                    ),
                    child: Text(
                      'Seus documentos ficam protegidos e criptografados no dispositivo.',
                      style: Theme.of(sheetCtx).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showTermsSheet() {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.termsMenu,
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Os dados pessoais coletados (nome, CPF, telefone e e-mail) '
                    'são utilizados exclusivamente para emissão nominal de bilhetes '
                    'rodoviários, cumprimento de normas de transporte de passageiros e '
                    'atendimento ao viajante conforme a Lei Geral de Proteção de Dados (LGPD).',
                    style: Theme.of(sheetCtx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.continueButton,
                    fullWidth: true,
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmLgpdDeletion() {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          final tokens = sheetCtx.tokens;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(LucideIcons.shieldAlert, size: 32, color: tokens.danger),
                  const SizedBox(height: 10),
                  Text(
                    l10n.deleteAccountLgpd,
                    textAlign: TextAlign.center,
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ao confirmar, encerraremos sua sessão neste aparelho e '
                    'registraremos a solicitação de exclusão definitiva dos seus '
                    'dados pessoais.',
                    textAlign: TextAlign.center,
                    style: Theme.of(sheetCtx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: l10n.confirmCancellationButton,
                    variant: AppButtonVariant.danger,
                    fullWidth: true,
                    onPressed: () async {
                      Navigator.of(sheetCtx).pop();
                      await ref.read(authSessionProvider.notifier).signOut();
                      await ref
                          .read(avatarPathProvider.notifier)
                          .updateAvatarPath(null);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Solicitação registrada e sessão encerrada com segurança.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: l10n.keepMyTripButton,
                    variant: AppButtonVariant.outline,
                    fullWidth: true,
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final user = ref.watch(authSessionProvider);
    final themeMode = ref.watch(themeModeProvider);
    final tenant = ref.watch(tenantThemeConfigProvider);
    final versionAsync = ref.watch(_appVersionProvider);
    final bottomSpace = MediaQuery.viewPaddingOf(context).bottom + 104;

    ref.listen<int>(shellScrollToTopTickProvider, (_, _) {
      if (_scrollController.hasClients) {
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        if (reduceMotion) {
          _scrollController.jumpTo(0);
        } else {
          unawaited(
            _scrollController.animateTo(
              0,
              duration: AppMotion.enter,
              curve: AppMotion.easeOutStrong,
            ),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho da aba Minha conta
          Container(
            padding: EdgeInsets.fromLTRB(
              12,
              MediaQuery.viewPaddingOf(context).top + 8,
              12,
              12,
            ),
            decoration: BoxDecoration(
              color: tokens.surface,
              border: Border(bottom: BorderSide(color: tokens.hairline)),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.drawerOpenMenuLabel,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    LucideIcons.menu,
                    size: 22,
                    color: tokens.inkPrimary,
                  ),
                  onPressed: () {
                    unawaited(HapticFeedback.lightImpact());
                    Scaffold.maybeOf(context)?.openDrawer();
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.profileTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: CraftResponsiveWidth(
              maxWidth: 840,
              child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomSpace),
              children: [
                if (user == null) ...[
                  // Cartão de visitante quando desconectado
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(tokens.cardRadius),
                      border: Border.all(color: tokens.hairline),
                      boxShadow: tokens.cardShadow,
                    ),
                    child: Column(
                      children: [
                        const UserAvatarWidget(size: 64),
                        const SizedBox(height: 14),
                        Text(
                          l10n.signInTitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.signInSubtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 18),
                        AppButton(
                          label: l10n.signInButton,
                          icon: LucideIcons.logIn,
                          fullWidth: true,
                          onPressed: () => unawaited(context.push('/login')),
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          label: l10n.quickAccessProfileButton,
                          variant: AppButtonVariant.outline,
                          fullWidth: true,
                          onPressed: () {
                            unawaited(HapticFeedback.mediumImpact());
                            ref
                                .read(authSessionProvider.notifier)
                                .signInQuickDefault();
                          },
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Cartão do passageiro autenticado com foto real (Câmera / Galeria)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(tokens.cardRadius),
                      border: Border.all(color: tokens.hairline),
                      boxShadow: tokens.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          button: true,
                          label: l10n.changePhotoTitle,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => unawaited(
                              showAvatarPhotoPickerSheet(context, ref),
                            ),
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const UserAvatarWidget(size: 68),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: tokens.accentCta,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: tokens.surface,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        LucideIcons.camera,
                                        size: 13,
                                        color: tokens.onAccentCta,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.surfaceMuted,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'CPF ${maskCpf(user.cpf)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)
                                      .tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Aparência (Claro / Escuro / Sistema)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: BorderRadius.circular(tokens.cardRadius),
                    border: Border.all(color: tokens.hairline),
                    boxShadow: tokens.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.palette,
                            size: 18,
                            color: tokens.inkPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.appearanceMenu,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final option in [
                            (
                              mode: ThemeMode.system,
                              label: l10n.themeSystem,
                              icon: LucideIcons.smartphone,
                            ),
                            (
                              mode: ThemeMode.light,
                              label: l10n.themeLight,
                              icon: LucideIcons.sun,
                            ),
                            (
                              mode: ThemeMode.dark,
                              label: l10n.themeDark,
                              icon: LucideIcons.moon,
                            ),
                          ]) ...[
                            Expanded(
                              child: _ThemeOptionButton(
                                label: option.label,
                                icon: option.icon,
                                selected: themeMode == option.mode,
                                onTap: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  unawaited(
                                    ref
                                        .read(themeModeProvider.notifier)
                                        .setThemeMode(option.mode),
                                  );
                                },
                              ),
                            ),
                            if (option.mode != ThemeMode.dark)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Lista de opções da conta
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(tokens.cardRadius),
                    boxShadow: tokens.cardShadow,
                  ),
                  child: Material(
                    color: tokens.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(tokens.cardRadius),
                      side: BorderSide(color: tokens.hairline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        if (user != null) ...[
                          _MenuTile(
                            icon: LucideIcons.idCard,
                            label: l10n.personalDataMenu,
                            onTap: () => _showPersonalDataSheet(user),
                          ),
                          const Divider(height: 1),
                          _MenuTile(
                            icon: LucideIcons.camera,
                            label: l10n.changePhotoTitle,
                            onTap: () => unawaited(
                              showAvatarPhotoPickerSheet(context, ref),
                            ),
                          ),
                          const Divider(height: 1),
                        ],
                        _MenuTile(
                          icon: LucideIcons.shieldCheck,
                          label: l10n.termsMenu,
                          onTap: _showTermsSheet,
                        ),
                        const Divider(height: 1),
                        _MenuTile(
                          icon: LucideIcons.messageCircle,
                          label: l10n.whatsappContactMenu,
                          onTap: () =>
                              unawaited(_openWhatsapp(tenant.supportWhatsapp)),
                        ),
                        if (user != null) ...[
                          const Divider(height: 1),
                          _MenuTile(
                            icon: LucideIcons.trash2,
                            label: l10n.deleteAccountLgpd,
                            tintColor: tokens.danger,
                            onTap: _confirmLgpdDeletion,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (user != null) ...[
                  const SizedBox(height: 14),
                  AppButton(
                    label: l10n.drawerSignOut,
                    icon: LucideIcons.logOut,
                    variant: AppButtonVariant.outline,
                    fullWidth: true,
                    onPressed: () async {
                      unawaited(HapticFeedback.mediumImpact());
                      await ref.read(authSessionProvider.notifier).signOut();
                    },
                  ),
                ],

                const SizedBox(height: 18),
                Center(
                  child: versionAsync.when(
                    data: (info) => Text(
                      l10n.appVersionLabel(info.version, info.buildNumber),
                      style: Theme.of(context).textTheme.labelSmall?.tabular,
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : AppMotion.micro,
              curve: AppMotion.easeOutStrong,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? tokens.brandPrimary : tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? tokens.brandPrimary : tokens.hairline,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? tokens.onBrandPrimary : tokens.inkPrimary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color:
                            selected ? tokens.onBrandPrimary : tokens.inkPrimary,
                        fontWeight: FontWeight.w700,
                      ),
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

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tintColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final fg = tintColor ?? tokens.inkPrimary;
    return ListTile(
      minTileHeight: 54,
      leading: Icon(icon, size: 19, color: fg),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
      trailing: Icon(
        LucideIcons.chevronRight,
        size: 18,
        color: tokens.inkMuted,
      ),
      onTap: onTap,
    );
  }
}

class _DataLine extends StatelessWidget {
  const _DataLine({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 2),
        Text(value, style: tabular ? base?.tabular : base),
      ],
    );
  }
}
