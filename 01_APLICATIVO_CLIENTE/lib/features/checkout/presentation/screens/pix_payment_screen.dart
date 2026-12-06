import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/exports.dart';

/// Etapa 4 do checkout: cobrança Pix com QR Code de alto contraste, cópia e confirmação instantânea.
class PixPaymentScreen extends ConsumerStatefulWidget {
  const PixPaymentScreen({
    super.key,
    required this.reservationId,
  });

  final String reservationId;

  @override
  ConsumerState<PixPaymentScreen> createState() => _PixPaymentScreenState();
}

class _PixPaymentScreenState extends ConsumerState<PixPaymentScreen> {
  Timer? _timer;
  int _secondsLeft = 600;
  bool _copied = false;
  bool _confirming = false;
  String? _errorMessage;
  bool _needsResolution = false;

  @override
  void initState() {
    super.initState();
    _syncClock();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _syncClock());
  }

  void _syncClock() {
    final pix = ref.read(checkoutSessionProvider).pixPayment;
    if (pix == null) return;
    final diff = pix.expiresAt.difference(DateTime.now().toUtc()).inSeconds;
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

  Future<void> _copyPixCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    unawaited(HapticFeedback.lightImpact());
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _confirmPayment(PixPaymentRecord pix) async {
    if (_confirming) return;
    setState(() {
      _confirming = true;
      _errorMessage = null;
    });

    final result = await ref.read(bookingGatewayProvider).confirmPixPayment(
          reservationId: pix.reservationId,
          amountCents: pix.amountCents,
        );

    if (!mounted) return;
    setState(() => _confirming = false);

    switch (result) {
      case FailureResult<PixConfirmationResult>(:final failure):
        unawaited(HapticFeedback.heavyImpact());
        setState(() => _errorMessage = failure.message);
        return;
      case Success<PixConfirmationResult>(:final value):
        if (value.outcome == PixConfirmationOutcome.needsResolution) {
          unawaited(HapticFeedback.heavyImpact());
          setState(() {
            _needsResolution = true;
            _errorMessage =
                'Esta cobrança venceu antes da compensação. Selecione uma nova viagem ou fale com o suporte.';
          });
          return;
        }
        unawaited(HapticFeedback.mediumImpact());
        ref
            .read(checkoutSessionProvider.notifier)
            .setConfirmedTickets(value.tickets);
        ref.invalidate(myTicketsProvider);
        context.go('/checkout/confirmed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final session = ref.watch(checkoutSessionProvider);
    final pix = session.pixPayment;
    final reservation = session.reservation;

    if (pix == null || reservation == null) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Column(
          children: [
            AppPageHeader(title: l10n.pixPaymentTitle),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: LucideIcons.qrCode,
                    title: l10n.pixExpiredAlert,
                    subtitle: l10n.seatHoldNotice,
                    actionLabel: l10n.searchNewTripButton,
                    onAction: () => context.go('/home'),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final shortCode = widget.reservationId.length >= 8
        ? widget.reservationId.substring(0, 8).toUpperCase()
        : widget.reservationId.toUpperCase();
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    final isExpired = _secondsLeft == 0 || _needsResolution;

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        children: [
          AppPageHeader(
            title: l10n.pixPaymentTitle,
            subtitle: '${l10n.reservationNumberPrefix}$shortCode',
          ),
          const CheckoutStepper(currentStep: 4),
          Expanded(
            child: CraftResponsiveWidth(
              maxWidth: 640,
              child: ListView(
              padding: edgeToEdgeListPadding(context, top: 14, extraBottom: 28),
              children: [
                // Regressivo de validade do Pix
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isExpired ? tokens.dangerSurface : tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (isExpired ? tokens.danger : tokens.hairline),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isExpired ? LucideIcons.circleAlert : LucideIcons.clock,
                        size: 16,
                        color: isExpired ? tokens.danger : tokens.inkPrimary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isExpired
                              ? l10n.pixExpiredAlert
                              : 'Código válido por $mins:$secs',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: isExpired
                                    ? tokens.danger
                                    : tokens.inkPrimary,
                                fontWeight: FontWeight.w700,
                              )
                              .tabular,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Cartão principal do QR Code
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
                      Text(
                        l10n.scanQrHeadline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.scanQrBody,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 18),

                      // Moldura branca permanente garante leitura óptica mesmo em Dark Mode
                      Semantics(
                        image: true,
                        label: 'QR Code Pix no valor de ${formatCentsBrl(pix.amountCents)}',
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: QrImageView(
                            data: pix.pixQrPayload,
                            version: QrVersions.auto,
                            size: 184,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        l10n.totalToPayLabel,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatCentsBrl(pix.amountCents),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)
                            .tabular,
                      ),
                      const SizedBox(height: 16),

                      // Chave Pix Copia e Cola
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surfaceMuted,
                          borderRadius:
                              BorderRadius.circular(tokens.controlRadius),
                          border: Border.all(color: tokens.hairline),
                        ),
                        child: Text(
                          pix.pixQrPayload,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(fontFamily: 'monospace'),
                        ),
                      ),
                      const SizedBox(height: 12),

                      AppButton(
                        label: _copied
                            ? l10n.pixCodeCopiedButton
                            : l10n.copyPixCodeButton,
                        icon: _copied ? LucideIcons.check : LucideIcons.copy,
                        variant: _copied
                            ? AppButtonVariant.secondary
                            : AppButtonVariant.outline,
                        fullWidth: true,
                        onPressed: () => _copyPixCode(pix.pixQrPayload),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                if (_errorMessage != null) ...[
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tokens.dangerSurface,
                        borderRadius: BorderRadius.circular(tokens.controlRadius),
                        border: Border.all(
                          color: tokens.danger.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.circleAlert,
                            size: 18,
                            color: tokens.danger,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: tokens.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (!isExpired) ...[
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: tokens.accentText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.awaitingPaymentStatus,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: tokens.inkPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: l10n.confirmPixInstantButton,
                    icon: LucideIcons.circleCheck,
                    fullWidth: true,
                    isLoading: _confirming,
                    onPressed:
                        _confirming ? null : () => _confirmPayment(pix),
                  ),
                ] else ...[
                  AppButton(
                    label: l10n.searchNewTripButton,
                    icon: LucideIcons.search,
                    fullWidth: true,
                    onPressed: () {
                      ref.read(checkoutSessionProvider.notifier).reset();
                      context.go('/home');
                    },
                  ),
                ],

                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.shieldCheck,
                      size: 16,
                      color: tokens.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.pixSecurityFooter,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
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
