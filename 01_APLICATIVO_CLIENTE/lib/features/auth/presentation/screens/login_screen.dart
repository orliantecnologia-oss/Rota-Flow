import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

/// Tela de acesso do passageiro com e-mail/telefone, senha e verificação rápida.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.redirectTo = '/home',
  });

  final String redirectTo;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController =
      TextEditingController(text: 'rodrigo@rotaflow.com.br');
  final _passwordController = TextEditingController(text: '******');
  bool _showPassword = false;
  bool _submitting = false;
  String? _notice;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _notice = null;
    });

    final result = await ref
        .read(authSessionProvider.notifier)
        .signIn(_identifierController.text);

    if (!mounted) return;
    setState(() => _submitting = false);

    result.when(
      onSuccess: (_) {
        unawaited(HapticFeedback.mediumImpact());
        context.go(widget.redirectTo);
      },
      onFailure: (failure) {
        unawaited(HapticFeedback.heavyImpact());
        setState(() => _notice = failure.message);
      },
    );
  }

  Future<void> _signInWithVerificationCode() async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(HapticFeedback.lightImpact());
    final id = _identifierController.text.trim().isEmpty
        ? 'rodrigo@rotaflow.com.br'
        : _identifierController.text.trim();

    setState(() {
      _notice = context.l10n.verificationCodeSent(id);
      _submitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 550));
    await ref.read(authSessionProvider.notifier).signIn(id);
    if (!mounted) return;
    setState(() => _submitting = false);
    context.go(widget.redirectTo);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: tokens.surface,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero superior Navy com foto de ônibus
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF10243A),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.25,
                      child: Image.asset(
                        'assets/images/banana-bus-hero.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      MediaQuery.viewPaddingOf(context).top + 20,
                      24,
                      32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const RotaFlowLogo(
                              variant: RotaFlowLogoVariant.light,
                              size: RotaFlowLogoSize.md,
                            ),
                            IconButton(
                              onPressed: () => context.go('/home'),
                              tooltip: l10n.backToHomeButton,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon: const Icon(
                                LucideIcons.x,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          '${l10n.loginWelcomeLine1}\n${l10n.loginWelcomeLine2}',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 260),
                          child: Text(
                            l10n.loginSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: const Color(0xFFE2E8F0)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF28C38),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Formulário
            CraftResponsiveWidth(
              maxWidth: 520,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _identifierController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.username],
                      decoration: InputDecoration(
                        labelText: l10n.emailOrPhoneLabel,
                        prefixIcon: const Icon(LucideIcons.mail, size: 18),
                      ),
                      validator: (v) => (v == null || v.trim().length < 4)
                          ? 'Informe seu e-mail ou telefone'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l10n.passwordLabel,
                        prefixIcon: const Icon(LucideIcons.lock, size: 18),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _showPassword = !_showPassword),
                          tooltip:
                              _showPassword ? 'Ocultar senha' : 'Mostrar senha',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: Icon(
                            _showPassword
                                ? LucideIcons.eyeOff
                                : LucideIcons.eye,
                            size: 18,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Informe sua senha'
                          : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          setState(() => _notice = l10n.forgotPasswordSent);
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: tokens.inkPrimary,
                        ),
                        child: Text(
                          l10n.forgotPasswordLabel,
                          style: const TextStyle(
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ),
                    if (_notice != null) ...[
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: tokens.successSurface,
                            borderRadius:
                                BorderRadius.circular(tokens.controlRadius),
                            border: Border.all(
                              color: tokens.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _notice!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: tokens.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ],
                    AppButton(
                      label: l10n.signInButton,
                      trailingIcon: LucideIcons.arrowRight,
                      fullWidth: true,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(child: Divider(color: tokens.hairline)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.orContinueWith,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Expanded(child: Divider(color: tokens.hairline)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: l10n.signInWithCodeButton,
                      icon: LucideIcons.shieldCheck,
                      variant: AppButtonVariant.outline,
                      fullWidth: true,
                      onPressed: _signInWithVerificationCode,
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${l10n.noAccountPrompt} ',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: () => unawaited(context.push('/register')),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            foregroundColor: tokens.accentText,
                          ),
                          child: Text(
                            l10n.createAccountLink,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
