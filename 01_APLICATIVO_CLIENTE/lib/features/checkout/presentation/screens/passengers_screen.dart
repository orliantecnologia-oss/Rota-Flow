import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

class _PassengerControllers {
  _PassengerControllers({
    required String name,
    required String cpf,
    required this.boardingStopId,
    required this.alightingStopId,
  })  : nameController = TextEditingController(text: name),
        cpfController = TextEditingController(
          text: cpf.isEmpty ? '' : formatCpf(cpf),
        ),
        nameFocus = FocusNode(),
        cpfFocus = FocusNode();

  final TextEditingController nameController;
  final TextEditingController cpfController;
  final FocusNode nameFocus;
  final FocusNode cpfFocus;
  String boardingStopId;
  String alightingStopId;

  void dispose() {
    nameController.dispose();
    cpfController.dispose();
    nameFocus.dispose();
    cpfFocus.dispose();
  }
}

/// Etapa 2 do checkout: preenchimento nominal e documentos de cada passageiro.
class PassengersScreen extends ConsumerStatefulWidget {
  const PassengersScreen({super.key});

  @override
  ConsumerState<PassengersScreen> createState() => _PassengersScreenState();
}

class _PassengersScreenState extends ConsumerState<PassengersScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final List<_PassengerControllers> _forms = <_PassengerControllers>[];
  bool _sameAsBuyer = true;
  bool _initialized = false;
  String? _validationError;

  @override
  void dispose() {
    for (final form in _forms) {
      form.dispose();
    }
    super.dispose();
  }

  void _ensureInitialized(CheckoutSessionState session) {
    if (_initialized || !session.hasActiveSeatHold) return;
    _initialized = true;
    for (final p in session.passengers) {
      _forms.add(
        _PassengerControllers(
          name: p.fullName,
          cpf: p.cpf,
          boardingStopId: p.boardingStopId,
          alightingStopId: p.alightingStopId,
        ),
      );
    }
  }

  void _toggleSameAsBuyer(bool value) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _sameAsBuyer = value;
      if (_forms.isEmpty) return;
      final buyer = ref.read(authSessionProvider);
      if (value && buyer != null) {
        _forms.first.nameController.text = buyer.fullName;
        _forms.first.cpfController.text = formatCpf(buyer.cpf);
      } else if (!value) {
        _forms.first.nameController.clear();
        _forms.first.cpfController.clear();
      }
    });
  }

  void _submit(CheckoutSessionState session) {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      unawaited(HapticFeedback.heavyImpact());
      setState(
        () => _validationError =
            'Revise os campos destacados antes de continuar.',
      );
      for (final form in _forms) {
        final nameOk = form.nameController.text.trim().length >= 3 &&
            form.nameController.text.trim().contains(' ');
        if (!nameOk) {
          form.nameFocus.requestFocus();
          return;
        }
        if (!isValidCpf(form.cpfController.text)) {
          form.cpfFocus.requestFocus();
          return;
        }
      }
      return;
    }

    setState(() => _validationError = null);
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(HapticFeedback.mediumImpact());

    final updated = <PassengerTicketInput>[];
    for (var i = 0; i < session.passengers.length; i++) {
      final original = session.passengers[i];
      final form = _forms[i];
      updated.add(
        original.copyWith(
          fullName: form.nameController.text.trim(),
          cpf: form.cpfController.text.replaceAll(RegExp(r'\D'), ''),
          boardingStopId: form.boardingStopId,
          alightingStopId: form.alightingStopId,
        ),
      );
    }

    ref.read(checkoutSessionProvider.notifier).setPassengers(updated);
    unawaited(context.push('/checkout/summary'));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final session = ref.watch(checkoutSessionProvider);
    final trip = session.trip;

    _ensureInitialized(session);

    if (trip == null || !session.hasActiveSeatHold || _forms.isEmpty) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Column(
          children: [
            AppPageHeader(title: l10n.passengersTitle),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: LucideIcons.armchair,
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

    final boardingStops = trip.stops.where((s) => s.allowsBoarding).toList();
    final alightingStops = trip.stops.where((s) => s.allowsAlighting).toList();

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        children: [
          AppPageHeader(
            title: l10n.passengersTitle,
            subtitle:
                '${trip.originCity} → ${trip.destinationCity} • ${formatTimeSp(trip.departsAt)}',
          ),
          const CheckoutStepper(currentStep: 2),
          Expanded(
            child: CraftResponsiveWidth(
              maxWidth: 680,
              child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  if (session.holdExpiresAt != null) ...[
                    HoldCountdownBadge(expiresAt: session.holdExpiresAt!),
                    const SizedBox(height: 12),
                  ],

                  Text(
                    l10n.passengersSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.inkMuted,
                        ),
                  ),
                  const SizedBox(height: 12),

                  if (ref.watch(authSessionProvider) != null) ...[
                    Material(
                      color: tokens.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        side: BorderSide(color: tokens.hairline),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SwitchListTile.adaptive(
                        value: _sameAsBuyer,
                        onChanged: _toggleSameAsBuyer,
                        activeThumbColor: tokens.accentCta,
                        title: Text(
                          l10n.sameAsBuyerLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_validationError != null) ...[
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tokens.dangerSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.controlRadius),
                          border: Border.all(
                            color: tokens.danger.withValues(alpha: 0.35),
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
                                _validationError!,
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

                  for (var i = 0; i < session.passengers.length; i++) ...[
                    _PassengerFormCard(
                      key: ValueKey('pax_card_${session.passengers[i].tripSeatId}'),
                      index: i + 1,
                      seatLabel: session.passengers[i].seatLabel,
                      controllers: _forms[i],
                      nextFocus: i + 1 < _forms.length
                          ? _forms[i + 1].nameFocus
                          : null,
                      boardingStops: boardingStops,
                      alightingStops: alightingStops,
                      onBoardingChanged: (id) {
                        if (id != null) {
                          setState(() => _forms[i].boardingStopId = id);
                        }
                      },
                      onAlightingChanged: (id) {
                        if (id != null) {
                          setState(() => _forms[i].alightingStopId = id);
                        }
                      },
                    ),
                    if (i < session.passengers.length - 1)
                      const SizedBox(height: 14),
                  ],
                ],
                ),
              ),
            ),
          ),

          // Rodapé fixo com subtotal e botão Continuar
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
                        l10n.subtotalLabel,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        formatCentsBrl(session.subtotalCents),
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
                    label: l10n.continueButton,
                    trailingIcon: LucideIcons.arrowRight,
                    fullWidth: true,
                    onPressed: () => _submit(session),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PassengerFormCard extends StatelessWidget {
  const _PassengerFormCard({
    super.key,
    required this.index,
    required this.seatLabel,
    required this.controllers,
    required this.nextFocus,
    required this.boardingStops,
    required this.alightingStops,
    required this.onBoardingChanged,
    required this.onAlightingChanged,
  });

  final int index;
  final String seatLabel;
  final _PassengerControllers controllers;
  final FocusNode? nextFocus;
  final List<TripStop> boardingStops;
  final List<TripStop> alightingStops;
  final ValueChanged<String?> onBoardingChanged;
  final ValueChanged<String?> onAlightingChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Container(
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
              Icon(LucideIcons.user, size: 18, color: tokens.inkPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.passengerCardTitle(index),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.accent.withValues(
                    alpha: tokens.isDark ? 0.18 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.seatLabelShort(seatLabel),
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
          const SizedBox(height: 14),

          TextFormField(
            controller: controllers.nameController,
            focusNode: controllers.nameFocus,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onFieldSubmitted: (_) => controllers.cpfFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: l10n.fullNameHint,
              hintText: l10n.passengerNamePlaceholder,
              prefixIcon: const Icon(LucideIcons.idCard, size: 18),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.length < 3 || !text.contains(' ')) {
                return 'Informe o nome completo igual ao documento.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: controllers.cpfController,
            focusNode: controllers.cpfFocus,
            keyboardType: TextInputType.number,
            textInputAction:
                nextFocus != null ? TextInputAction.next : TextInputAction.done,
            inputFormatters: [CpfInputFormatter()],
            onFieldSubmitted: (_) {
              if (nextFocus != null) {
                nextFocus!.requestFocus();
              } else {
                FocusManager.instance.primaryFocus?.unfocus();
              }
            },
            decoration: InputDecoration(
              labelText: l10n.cpfHint,
              hintText: l10n.cpfPlaceholder,
              prefixIcon: const Icon(LucideIcons.fileText, size: 18),
            ),
            style: Theme.of(context).textTheme.bodyMedium?.tabular,
            validator: (value) {
              if (!isValidCpf(value ?? '')) {
                return 'Digite um CPF válido para emissão do bilhete.';
              }
              return null;
            },
          ),

          if (boardingStops.length > 1) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: controllers.boardingStopId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.boardingInfoTitle),
              items: [
                for (final s in boardingStops)
                  DropdownMenuItem<String>(
                    value: s.id,
                    child: Text(
                      '${s.stopName} (${formatTimeSp(s.scheduledAt)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: onBoardingChanged,
            ),
          ],

          if (alightingStops.length > 1) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: controllers.alightingStopId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.destinationLabel),
              items: [
                for (final s in alightingStops)
                  DropdownMenuItem<String>(
                    value: s.id,
                    child: Text(
                      '${s.stopName} (${formatTimeSp(s.scheduledAt)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: onAlightingChanged,
            ),
          ],
        ],
      ),
    );
  }
}
