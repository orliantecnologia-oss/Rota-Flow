import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

/// Etapa 3 do checkout: revisão completa do trecho, passageiros, cupom e aceite de regras.
class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  final TextEditingController _couponController = TextEditingController();
  String? _couponFeedback;
  bool _couponValid = false;
  String? _submitError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final initialCode = ref.read(checkoutSessionProvider).couponCode;
    if (initialCode != null && initialCode.isNotEmpty) {
      _couponController.text = initialCode;
      _couponValid = true;
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon(String rawCode, int subtotalCents) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final clean = rawCode.trim().toUpperCase();
    if (clean.isEmpty) {
      ref
          .read(checkoutSessionProvider.notifier)
          .setCoupon(code: null, discountCents: 0);
      setState(() {
        _couponFeedback = null;
        _couponValid = false;
      });
      return;
    }

    _couponController.text = clean;
    final res =
        await ref.read(bookingGatewayProvider).validateCoupon(clean, subtotalCents);
    if (!mounted) return;

    if (res.valid) {
      unawaited(HapticFeedback.lightImpact());
      ref
          .read(checkoutSessionProvider.notifier)
          .setCoupon(code: clean, discountCents: res.discountCents);
      setState(() {
        _couponValid = true;
        _couponFeedback = res.message;
      });
    } else {
      unawaited(HapticFeedback.heavyImpact());
      ref
          .read(checkoutSessionProvider.notifier)
          .setCoupon(code: null, discountCents: 0);
      setState(() {
        _couponValid = false;
        _couponFeedback = res.message;
      });
    }
  }

  Future<void> _proceedToPix(CheckoutSessionState session) async {
    final l10n = context.l10n;
    final trip = session.trip;
    if (trip == null || !session.hasActiveSeatHold) return;

    if (!session.acceptedRules) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _submitError = l10n.acceptRulesError);
      return;
    }

    setState(() {
      _submitError = null;
      _submitting = true;
    });

    final gateway = ref.read(bookingGatewayProvider);
    final user = ref.read(authSessionProvider) ?? gateway.defaultUser;

    final reservationRes = await gateway.createReservation(
      tripId: trip.id,
      holdIds: session.holdIds,
      passengers: session.passengers,
      couponCode: session.couponCode,
      idempotencyKey: session.idempotencyKey,
      userId: user.id,
    );

    if (!mounted) return;

    switch (reservationRes) {
      case FailureResult<ReservationRecord>(:final failure):
        unawaited(HapticFeedback.heavyImpact());
        setState(() {
          _submitting = false;
          _submitError = failure.message;
        });
        return;
      case Success<ReservationRecord>(:final value):
        final pixRes = await gateway.createPixPayment(
          reservationId: value.id,
          userId: user.id,
        );
        if (!mounted) return;
        setState(() => _submitting = false);

        switch (pixRes) {
          case FailureResult<PixPaymentRecord>(:final failure):
            unawaited(HapticFeedback.heavyImpact());
            setState(() => _submitError = failure.message);
            return;
          case Success<PixPaymentRecord>(value: final pix):
            unawaited(HapticFeedback.mediumImpact());
            ref.read(checkoutSessionProvider.notifier).setReservationAndPix(
                  reservation: value,
                  pixPayment: pix,
                );
            unawaited(context.push('/checkout/pix/${value.id}'));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final session = ref.watch(checkoutSessionProvider);
    final trip = session.trip;

    if (trip == null || !session.hasActiveSeatHold) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Column(
          children: [
            AppPageHeader(title: l10n.summaryTitle),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: LucideIcons.receiptText,
                    title: l10n.holdExpiredLabel,
                    subtitle: l10n.seatHoldNotice,
                    actionLabel: l10n.backToHomeButton,
                    onAction: () => context.go('/home'),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final tripPassengersCard = Container(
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
          Text(
            '${trip.originCity} → ${trip.destinationCity}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${formatDateSp(trip.departsAt)} • '
            '${formatTimeSp(trip.departsAt)} - '
            '${formatTimeSp(trip.arrivesAt)} (${trip.categoryLabel})',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: tokens.inkMuted)
                .tabular,
          ),
          const Divider(height: 24),
          for (var i = 0; i < session.passengers.length; i++) ...[
            Row(
              children: [
                Icon(
                  LucideIcons.userCheck,
                  size: 16,
                  color: tokens.inkPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.passengers[i].fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: tokens.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'CPF ${maskCpf(session.passengers[i].cpf)}',
                        style: Theme.of(context).textTheme.labelSmall?.tabular,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.accent.withValues(
                      alpha: tokens.isDark ? 0.18 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.seatLabelShort(session.passengers[i].seatLabel),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(
                          color: tokens.accentText,
                          fontWeight: FontWeight.w800,
                        )
                        .tabular,
                  ),
                ),
              ],
            ),
            if (i < session.passengers.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );

    final couponCard = Container(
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
          Text(
            l10n.couponQuestion,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (value) =>
                      _applyCoupon(value, session.subtotalCents),
                  decoration: InputDecoration(
                    labelText: l10n.couponInputHint,
                    hintText: 'Ex.: ROTA10',
                    prefixIcon: const Icon(LucideIcons.tag, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: l10n.applyButton,
                variant: AppButtonVariant.secondary,
                compact: true,
                onPressed: () =>
                    _applyCoupon(_couponController.text, session.subtotalCents),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.quickCouponLabel,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              for (final code in const ['ROTA10', 'BEMVINDO'])
                _CouponChip(
                  code: code,
                  selected: session.couponCode == code,
                  onTap: () => _applyCoupon(code, session.subtotalCents),
                ),
            ],
          ),
          if (_couponFeedback != null) ...[
            const SizedBox(height: 8),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                _couponFeedback!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _couponValid ? tokens.success : tokens.danger,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ],
      ),
    );

    final financialSummaryCard = Container(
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
          Text(
            l10n.financialSummaryTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 12),
          _PriceRow(
            label: l10n.ticketsLineLabel(
              session.selectedSeats.length,
              formatCentsBrl(trip.basePriceCents),
            ),
            value: formatCentsBrl(session.subtotalCents),
          ),
          const SizedBox(height: 8),
          _PriceRow(
            label: l10n.convenienceFeeLabel,
            value: session.convenienceFeeCents == 0
                ? 'Grátis'
                : formatCentsBrl(session.convenienceFeeCents),
            valueColor:
                session.convenienceFeeCents == 0 ? tokens.success : null,
          ),
          if (session.discountCents > 0 && session.couponCode != null) ...[
            const SizedBox(height: 8),
            _PriceRow(
              label: l10n.discountLineLabel(session.couponCode!),
              value: '- ${formatCentsBrl(session.discountCents)}',
              valueColor: tokens.success,
            ),
          ],
          const Divider(height: 22),
          _PriceRow(
            label: l10n.totalLabel,
            value: formatCentsBrl(session.totalCents),
            bold: true,
          ),
        ],
      ),
    );

    final rulesCheckboxCard = Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        side: BorderSide(
          color: _submitError != null && !session.acceptedRules
              ? tokens.danger
              : tokens.hairline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: session.acceptedRules,
        activeColor: tokens.accentCta,
        checkColor: tokens.onAccentCta,
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (value) {
          unawaited(HapticFeedback.selectionClick());
          ref
              .read(checkoutSessionProvider.notifier)
              .setAcceptedRules(value ?? false);
          if (value ?? false) {
            setState(() => _submitError = null);
          }
        },
        title: Text(
          l10n.acceptRulesLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.inkPrimary,
              ),
        ),
      ),
    );

    final Widget? errorBanner = _submitError == null
        ? null
        : Semantics(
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
                      _submitError!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: tokens.danger,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 860;

          return Column(
            children: [
              AppPageHeader(
                title: l10n.summaryTitle,
                subtitle: '${trip.originCity} → ${trip.destinationCity}',
              ),
              const CheckoutStepper(currentStep: 3),
              if (isDesktop)
                Expanded(
                  child: CraftResponsiveWidth(
                    maxWidth: 1060,
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: edgeToEdgeListPadding(
                          context,
                          horizontal: 24,
                          top: 16,
                          extraBottom: 32,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (session.holdExpiresAt != null) ...[
                                    HoldCountdownBadge(
                                      expiresAt: session.holdExpiresAt!,
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  tripPassengersCard,
                                  const SizedBox(height: 14),
                                  couponCard,
                                  const SizedBox(height: 14),
                                  rulesCheckboxCard,
                                  if (errorBanner != null) ...[
                                    const SizedBox(height: 12),
                                    errorBanner,
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            SizedBox(
                              width: 360,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  financialSummaryCard,
                                  const SizedBox(height: 14),
                                  AppButton(
                                    label: l10n.goToPaymentButton,
                                    icon: LucideIcons.qrCode,
                                    fullWidth: true,
                                    isLoading: _submitting,
                                    onPressed: _submitting
                                        ? null
                                        : () => _proceedToPix(session),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else ...[
                Expanded(
                  child: CraftResponsiveWidth(
                    maxWidth: 680,
                    child: ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      children: [
                        if (session.holdExpiresAt != null) ...[
                          HoldCountdownBadge(expiresAt: session.holdExpiresAt!),
                          const SizedBox(height: 12),
                        ],
                        tripPassengersCard,
                        const SizedBox(height: 14),
                        couponCard,
                        const SizedBox(height: 14),
                        financialSummaryCard,
                        const SizedBox(height: 14),
                        rulesCheckboxCard,
                        if (errorBanner != null) ...[
                          const SizedBox(height: 12),
                          errorBanner,
                        ],
                      ],
                    ),
                  ),
                ),

                // Rodapé fixo com Total e Ir para pagamento (mobile)
                Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    MediaQuery.viewPaddingOf(context).bottom + 12,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    border: Border(top: BorderSide(color: tokens.hairline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.totalToPayLabel,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            Text(
                              formatCentsBrl(session.totalCents),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800)
                                  .tabular,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 6,
                        child: AppButton(
                          label: l10n.goToPaymentButton,
                          icon: LucideIcons.qrCode,
                          fullWidth: true,
                          isLoading: _submitting,
                          onPressed: _submitting
                              ? null
                              : () => _proceedToPix(session),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CouponChip extends StatefulWidget {
  const _CouponChip({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CouponChip> createState() => _CouponChipState();
}

class _CouponChipState extends State<_CouponChip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final selectedBg = tokens.isDark ? tokens.accentCta : tokens.brandPrimary;
    final selectedFg = tokens.isDark ? tokens.onAccentCta : tokens.onBrandPrimary;

    return Semantics(
      button: true,
      selected: widget.selected,
      excludeSemantics: true,
      label: 'Aplicar cupom ${widget.code}',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) {
          if (_focused != v) setState(() => _focused = v);
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Align(
              widthFactor: 1,
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : AppMotion.micro,
                curve: AppMotion.easeOutStrong,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: widget.selected ? selectedBg : tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _focused
                        ? tokens.accent
                        : (widget.selected
                            ? selectedBg
                            : tokens.controlBorder),
                    width: _focused ? 2.0 : 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.selected) ...[
                      Icon(LucideIcons.check, size: 13, color: selectedFg),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      widget.code,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                widget.selected ? selectedFg : tokens.inkPrimary,
                            fontWeight: FontWeight.w700,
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

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: bold
                ? Theme.of(context).textTheme.titleSmall
                : Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: (bold
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.bodyMedium)
              ?.copyWith(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: valueColor ?? tokens.inkPrimary,
              )
              .tabular,
        ),
      ],
    );
  }
}
