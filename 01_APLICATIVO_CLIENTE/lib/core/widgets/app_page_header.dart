import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_tokens.dart';
import 'rotaflow_logo.dart';

/// Cabeçalho padronizado para páginas empilhadas (resultados, detalhes, checkout e bilhete).
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    this.title,
    this.subtitle,
    this.showLogo = false,
    this.onBack,
    this.rightAction,
  });

  final String? title;
  final String? subtitle;
  final bool showLogo;
  final VoidCallback? onBack;
  final Widget? rightAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final topPad = MediaQuery.viewPaddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(8, topPad + 6, 8, 8),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(bottom: BorderSide(color: tokens.hairline)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              if (onBack != null) {
                onBack!();
              } else if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
            tooltip: 'Voltar',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(
              LucideIcons.arrowLeft,
              size: 20,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: showLogo
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RotaFlowLogo(
                        variant: tokens.isDark
                            ? RotaFlowLogoVariant.light
                            : RotaFlowLogoVariant.dark,
                        size: RotaFlowLogoSize.sm,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
          ),
          ?rightAction,
        ],
      ),
    );
  }
}
