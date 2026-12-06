import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_motion.dart';
import '../theme/app_tokens.dart';

/// Superfície tátil acessível com hit area mínima de 48x48dp, suporte completo a
/// navegação por teclado/switch, feedback háptico e redução de escala ao pressionar.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.child,
    this.haptic = true,
    this.mediumHaptic = false,
    this.enabled = true,
    this.pressScale = AppMotion.pressScale,
    this.hoverBorderRadius,
    this.hoverBorderColor,
    this.minSize = const BoxConstraints(minWidth: 48, minHeight: 48),
  });

  final VoidCallback? onTap;
  final String semanticLabel;
  final Widget child;
  final bool haptic;
  final bool mediumHaptic;
  final bool enabled;
  final double pressScale;
  final double? hoverBorderRadius;
  final Color? hoverBorderColor;
  final BoxConstraints minSize;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  void _setHovered(PointerEvent event, bool value) {
    final isFinePointer = event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad;
    if (!isFinePointer) {
      if (_hovered) setState(() => _hovered = false);
      return;
    }
    if (!widget.enabled || widget.onTap == null) {
      if (_hovered) setState(() => _hovered = false);
      return;
    }
    if (_hovered != value) {
      setState(() => _hovered = value);
    }
  }

  void _triggerTap() {
    if (!widget.enabled || widget.onTap == null) return;
    if (widget.haptic) {
      if (widget.mediumHaptic) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isInteractive = widget.enabled && widget.onTap != null;

    return Semantics(
      button: true,
      enabled: isInteractive,
      excludeSemantics: true,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: isInteractive,
        mouseCursor:
            isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) setState(() => _focused = focused);
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _triggerTap();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (e) => _setHovered(e, true),
          onExit: (e) => _setHovered(e, false),
          child: ConstrainedBox(
            constraints: widget.minSize,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              onTap: isInteractive ? _triggerTap : null,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: _focused
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          (widget.hoverBorderRadius ?? tokens.controlRadius) + 2,
                        ),
                        border: Border.all(color: tokens.accentCta, width: 2.2),
                      )
                    : (_hovered && !_pressed
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              widget.hoverBorderRadius ?? tokens.controlRadius,
                            ),
                            border: widget.hoverBorderColor != null
                                ? Border.all(
                                    color: widget.hoverBorderColor!,
                                    width: 1.4,
                                  )
                                : null,
                            color: tokens.isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : const Color(0xFF0F172A).withValues(alpha: 0.025),
                          )
                        : const BoxDecoration()),
                child: AnimatedScale(
                  scale: (!reduceMotion && _pressed)
                      ? widget.pressScale
                      : 1.0,
                  duration: reduceMotion ? Duration.zero : AppMotion.press,
                  curve: AppMotion.easeOutStrong,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum AppButtonVariant { primary, secondary, outline, danger, ghost }

/// Botão padrão do Design System RotaFlow com alvo >= 48dp, contraste WCAG e loading integrado.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.fullWidth = false,
    this.isLoading = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final bool fullWidth;
  final bool isLoading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final enabled = onPressed != null && !isLoading;

    final Color bg;
    final Color fg;
    final BorderSide? border;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = enabled ? tokens.accentCta : tokens.surfaceMuted;
        fg = enabled ? tokens.onAccentCta : tokens.inkMuted;
        border = null;
      case AppButtonVariant.secondary:
        bg = enabled ? tokens.brandPrimary : tokens.surfaceMuted;
        fg = enabled ? tokens.onBrandPrimary : tokens.inkMuted;
        border = null;
      case AppButtonVariant.outline:
        bg = tokens.surface;
        fg = enabled ? tokens.inkPrimary : tokens.inkMuted;
        border = BorderSide(
          color: enabled ? tokens.controlBorder : tokens.hairline,
          width: 1.4,
        );
      case AppButtonVariant.danger:
        bg = enabled ? tokens.danger : tokens.surfaceMuted;
        fg = enabled
            ? (tokens.isDark ? const Color(0xFF0B0F17) : Colors.white)
            : tokens.inkMuted;
        border = null;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = enabled ? tokens.danger : tokens.inkMuted;
        border = null;
    }

    final hasSheen =
        enabled && (variant == AppButtonVariant.primary || variant == AppButtonVariant.secondary);
    final child = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(tokens.controlRadius),
        border: border != null
            ? Border.fromBorderSide(border)
            : (hasSheen
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  )
                : null),
        boxShadow: (enabled && variant == AppButtonVariant.primary)
            ? [
                BoxShadow(
                  color: tokens.accentCta.withValues(alpha: 0.24),
                  offset: const Offset(0, 6),
                  blurRadius: 16,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: 48,
          minWidth: fullWidth ? double.infinity : 48,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 18,
            vertical: 12,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !isLoading,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Row(
                  mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: fg),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      Icon(trailingIcon, size: 18, color: fg),
                    ],
                  ],
                ),
              ),
              if (isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(fg),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return AppPressable(
      onTap: enabled ? onPressed : null,
      enabled: enabled,
      mediumHaptic: variant == AppButtonVariant.primary ||
          variant == AppButtonVariant.danger,
      semanticLabel: isLoading ? '$label, carregando' : label,
      child: child,
    );
  }
}

/// Botão destrutivo assimétrico (Emil Kowalski Hold-to-Confirm): preenchimento linear
/// ao segurar, retorno rápido com ease-out forte ao soltar antes do fim e suporte total a leitor de tela/teclado.
class AppHoldConfirmButton extends StatefulWidget {
  const AppHoldConfirmButton({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    this.holdDuration = const Duration(milliseconds: 1100),
    this.hintSuffix = 'Segure para confirmar',
  });

  final String label;
  final VoidCallback? onConfirmed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;
  final Duration holdDuration;
  final String hintSuffix;

  @override
  State<AppHoldConfirmButton> createState() => _AppHoldConfirmButtonState();
}

class _AppHoldConfirmButtonState extends State<AppHoldConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _activePointer;
  Offset? _downPosition;
  bool _holding = false;
  bool _focused = false;
  bool _hovered = false;
  bool _completed = false;

  bool get _isInteractive =>
      widget.enabled && !widget.isLoading && widget.onConfirmed != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            _controller.value >= 0.999 &&
            _holding &&
            !_completed) {
          _completed = true;
          _holding = false;
          _activePointer = null;
          unawaited(HapticFeedback.heavyImpact());
          widget.onConfirmed?.call();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!_isInteractive || widget.isLoading || _activePointer != null) return;
    if (event.buttons != kPrimaryButton && event.kind == PointerDeviceKind.mouse) {
      return;
    }
    _activePointer = event.pointer;
    _downPosition = event.position;
    _completed = false;
    setState(() => _holding = true);
    unawaited(HapticFeedback.selectionClick());
    _controller.duration = widget.holdDuration;
    unawaited(_controller.forward(from: _controller.value));
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer || _downPosition == null) return;
    if ((event.position - _downPosition!).distance > kTouchSlop) {
      _cancelHold(event.pointer);
    }
  }

  void _cancelHold([int? pointer]) {
    if (pointer != null && pointer != _activePointer) return;
    _activePointer = null;
    _downPosition = null;
    if (!_holding) return;
    setState(() => _holding = false);
    if (!_completed) {
      // Saída assimétrica rápida com animateBack (status -> dismissed, jamais completed)
      unawaited(
        _controller.animateBack(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: AppMotion.easeOutStrong,
        ),
      );
    }
  }

  void _setHovered(PointerEvent event, bool value) {
    final isFinePointer = event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad;
    if (!isFinePointer || !_isInteractive) {
      if (_hovered) setState(() => _hovered = false);
      return;
    }
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dangerFg = tokens.danger;
    final fillBg = tokens.danger;
    final baseBg = _isInteractive ? tokens.dangerSurface : tokens.surfaceMuted;

    return Semantics(
      button: true,
      enabled: _isInteractive,
      excludeSemantics: true,
      label: widget.isLoading
          ? '${widget.label}, carregando'
          : '${widget.label} (${widget.hintSuffix})',
      onTap: _isInteractive ? widget.onConfirmed : null,
      child: FocusableActionDetector(
        enabled: _isInteractive,
        mouseCursor:
            _isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) setState(() => _focused = focused);
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (_isInteractive) {
                unawaited(HapticFeedback.mediumImpact());
                widget.onConfirmed?.call();
              }
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (e) => _setHovered(e, true),
          onExit: (e) => _setHovered(e, false),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: (e) => _cancelHold(e.pointer),
            onPointerCancel: (e) => _cancelHold(e.pointer),
            child: AnimatedScale(
              scale: (!reduceMotion && _holding) ? AppMotion.pressScale : 1.0,
              duration: reduceMotion ? Duration.zero : AppMotion.press,
              curve: AppMotion.easeOutStrong,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(tokens.controlRadius),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: baseBg,
                    borderRadius: BorderRadius.circular(tokens.controlRadius),
                    border: Border.all(
                      color: _focused
                          ? tokens.accentCta
                          : (_isInteractive
                              ? tokens.danger.withValues(alpha: _hovered ? 0.85 : 0.45)
                              : tokens.hairline),
                      width: _focused ? 2.2 : 1.4,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 50,
                      minWidth: double.infinity,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: _controller.value.clamp(0.0, 1.0),
                                  heightFactor: 1.0,
                                  child: ColoredBox(color: fillBg),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              final filledPastHalf = _controller.value > 0.45;
                              final labelColor = !_isInteractive
                                  ? tokens.inkMuted
                                  : (filledPastHalf
                                      ? (tokens.isDark
                                          ? const Color(0xFF0B0F17)
                                          : Colors.white)
                                      : dangerFg);
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Visibility(
                                    visible: !widget.isLoading,
                                    maintainSize: true,
                                    maintainAnimation: true,
                                    maintainState: true,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (widget.icon != null) ...[
                                          Icon(
                                            widget.icon,
                                            size: 17,
                                            color: labelColor,
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Flexible(
                                          child: Text(
                                            _holding
                                                ? '${widget.label}...'
                                                : widget.label,
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color: labelColor,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (widget.isLoading)
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          dangerFg,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
