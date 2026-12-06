import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

/// Tela de cadastro completo com validação de CPF, telefone e aceite LGPD.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showPass = false;
  bool _acceptedTerms = false;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cpfCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_acceptedTerms) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() {
        _errorMessage =
            'Você precisa aceitar os Termos de Uso e Política de Privacidade.';
      });
      return;
    }

    setState(() => _submitting = true);
    final res = await ref.read(authSessionProvider.notifier).register(
          fullName: _nameCtrl.text,
          cpf: _cpfCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
        );

    if (!mounted) return;
    setState(() => _submitting = false);

    res.when(
      onSuccess: (_) {
        unawaited(HapticFeedback.mediumImpact());
        context.go('/home');
      },
      onFailure: (failure) {
        unawaited(HapticFeedback.heavyImpact());
        setState(() => _errorMessage = failure.message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: tokens.surface,
      body: Column(
        children: [
          const AppPageHeader(showLogo: true),
          Expanded(
            child: CraftResponsiveWidth(
              maxWidth: 520,
              child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: edgeToEdgeListPadding(
                context,
                horizontal: 24,
                top: 20,
                extraBottom: 32,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.registerTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.registerSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tokens.accentCta,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: tokens.dangerSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.controlRadius),
                          border: Border.all(
                            color: tokens.danger.withValues(alpha: 0.4),
                          ),
                        ),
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
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.fullNameHint,
                        prefixIcon: const Icon(LucideIcons.user, size: 18),
                      ),
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Informe seu nome completo'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _cpfCtrl,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.number,
                      inputFormatters: [CpfInputFormatter()],
                      style: Theme.of(context).textTheme.bodyLarge?.tabular,
                      decoration: InputDecoration(
                        labelText: l10n.cpfHint,
                        hintText: l10n.cpfPlaceholder,
                        prefixIcon:
                            const Icon(LucideIcons.creditCard, size: 18),
                      ),
                      validator: (v) => (v == null || !isValidCpf(v))
                          ? 'CPF inválido'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailCtrl,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.emailHint,
                        prefixIcon: const Icon(LucideIcons.mail, size: 18),
                      ),
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (!text.contains('@') || !text.contains('.')) {
                          return 'E-mail inválido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneCtrl,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [PhoneBrInputFormatter()],
                      style: Theme.of(context).textTheme.bodyLarge?.tabular,
                      decoration: InputDecoration(
                        labelText: l10n.phoneHint,
                        prefixIcon: const Icon(LucideIcons.phone, size: 18),
                      ),
                      validator: (v) {
                        final digits =
                            (v ?? '').replaceAll(RegExp(r'\D'), '');
                        return digits.length < 10
                            ? 'Telefone com DDD inválido'
                            : null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: !_showPass,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.passwordLabel,
                        prefixIcon: const Icon(LucideIcons.lock, size: 18),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _showPass = !_showPass),
                          tooltip:
                              _showPass ? 'Ocultar senha' : 'Mostrar senha',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: Icon(
                            _showPass ? LucideIcons.eyeOff : LucideIcons.eye,
                            size: 18,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'A senha deve ter pelo menos 6 caracteres'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmCtrl,
                      obscureText: !_showPass,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l10n.confirmPasswordHint,
                        prefixIcon: const Icon(LucideIcons.lock, size: 18),
                      ),
                      validator: (v) => (v != _passCtrl.text)
                          ? 'As senhas não conferem'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      value: _acceptedTerms,
                      onChanged: (val) {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() => _acceptedTerms = val ?? false);
                      },
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: tokens.accentCta,
                      title: Text.rich(
                        TextSpan(
                          style: Theme.of(context).textTheme.bodySmall,
                          children: [
                            TextSpan(text: l10n.termsAcceptancePrefix),
                            TextSpan(
                              text: l10n.termsOfUseLabel,
                              style: TextStyle(
                                color: tokens.inkPrimary,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: l10n.termsAcceptanceMiddle),
                            TextSpan(
                              text: l10n.privacyPolicyLabel,
                              style: TextStyle(
                                color: tokens.inkPrimary,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      label: l10n.createMyAccountButton,
                      trailingIcon: LucideIcons.arrowRight,
                      fullWidth: true,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${l10n.alreadyHaveAccountPrompt} ',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            foregroundColor: tokens.accentText,
                          ),
                          child: Text(
                            l10n.goToLoginLink,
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
          ),
        ],
      ),
    );
  }
}
