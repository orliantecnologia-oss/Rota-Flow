import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_tokens.dart';
import '../utils/display_extensions.dart';
import 'l10n_ext.dart';

/// Indicador regressivo de reserva temporária das poltronas com dígitos tabulares.
/// Evita interrupção contínua em leitores de tela, notificando apenas em marcos críticos.
class HoldCountdownBadge extends StatefulWidget {
  const HoldCountdownBadge({
    super.key,
    required this.expiresAt,
  });

  final DateTime expiresAt;

  @override
  State<HoldCountdownBadge> createState() => _HoldCountdownBadgeState();
}

class _HoldCountdownBadgeState extends State<HoldCountdownBadge> {
  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _syncSeconds();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _syncSeconds());
  }

  @override
  void didUpdateWidget(covariant HoldCountdownBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _syncSeconds();
    }
  }

  void _syncSeconds() {
    final diff = widget.expiresAt.difference(DateTime.now().toUtc()).inSeconds;
    final clamped = diff < 0 ? 0 : diff;
    if (mounted && clamped != _secondsLeft) {
      setState(() => _secondsLeft = clamped);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    final isExpired = _secondsLeft == 0;
    final isUrgent = _secondsLeft > 0 && _secondsLeft <= 120;
    final isMilestone = isExpired || _secondsLeft == 120;

    final Color bg;
    final Color fg;
    final Color iconColor;
    final IconData statusIcon;

    if (isExpired) {
      bg = tokens.dangerSurface;
      fg = tokens.danger;
      iconColor = tokens.danger;
      statusIcon = LucideIcons.circleAlert;
    } else if (isUrgent) {
      bg = tokens.warningSurface;
      fg = tokens.warning;
      iconColor = tokens.warning;
      statusIcon = LucideIcons.triangleAlert;
    } else {
      bg = tokens.surfaceMuted;
      fg = tokens.inkPrimary;
      iconColor = tokens.accentText;
      statusIcon = LucideIcons.clock;
    }

    final labelText = isExpired
        ? l10n.holdExpiredLabel
        : '${l10n.holdGuaranteedPrefix} $mins:$secs';

    return Semantics(
      container: true,
      liveRegion: isMilestone,
      excludeSemantics: true,
      label: labelText,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(tokens.pillRadius),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusIcon, size: 15, color: iconColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                labelText,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: fg)
                    .tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
