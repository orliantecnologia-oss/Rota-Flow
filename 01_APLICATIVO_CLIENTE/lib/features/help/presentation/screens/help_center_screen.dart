import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/exports.dart';

class _FaqItem {
  const _FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final String category;
  final String question;
  final String answer;
}

/// Central de ajuda com pesquisa em tempo real, categorias rápidas, FAQ e WhatsApp.
class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Todos';
  String _query = '';
  final Set<String> _expandedIds = <String>{'faq_1'};

  static const List<_FaqItem> _faqs = [
    _FaqItem(
      id: 'faq_1',
      category: 'Embarque',
      question: 'Como apresento minha passagem no embarque?',
      answer:
          'Basta abrir a aba Viagens, selecionar sua passagem e mostrar o QR Code na tela do celular junto com um documento oficial com foto.',
    ),
    _FaqItem(
      id: 'faq_2',
      category: 'Pagamentos',
      question: 'Quanto tempo leva a confirmação do pagamento via Pix?',
      answer:
          'A confirmação é instantânea. Assim que o banco concluir a transferência Pix, seu bilhete digital fica disponível automaticamente na aba Viagens.',
    ),
    _FaqItem(
      id: 'faq_3',
      category: 'Cancelamento',
      question: 'Posso cancelar ou pedir reembolso da passagem?',
      answer:
          'Sim. Cancelamentos com 24 horas ou mais de antecedência contam com estorno integral pelo Pix. Entre 24h e 2h antes do embarque aplica-se retenção de 20%.',
    ),
    _FaqItem(
      id: 'faq_4',
      category: 'Bagagem',
      question: 'Qual é o limite de bagagem incluído?',
      answer:
          'Você pode levar 1 mala despachada de até 23 kg no bagageiro e 1 mochila ou bolsa de mão na cabine.',
    ),
    _FaqItem(
      id: 'faq_5',
      category: 'Embarque',
      question: 'Com quantos minutos de antecedência devo chegar?',
      answer:
          'Recomendamos chegar ao ponto de embarque pelo menos 20 minutos antes do horário previsto para conferência tranquila de bagagem e documento.',
    ),
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsapp(String phone) async {
    unawaited(HapticFeedback.lightImpact());
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent('Olá! Preciso de ajuda com uma viagem na RotaFlow.')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final tenant = ref.watch(tenantThemeConfigProvider);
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

    const categories = ['Todos', 'Embarque', 'Pagamentos', 'Cancelamento', 'Bagagem'];
    final normalizedQuery = _query.trim().toLowerCase();
    final filteredFaqs = _faqs.where((item) {
      final matchesCat =
          _selectedCategory == 'Todos' || item.category == _selectedCategory;
      final matchesQuery = normalizedQuery.isEmpty ||
          item.question.toLowerCase().contains(normalizedQuery) ||
          item.answer.toLowerCase().contains(normalizedQuery);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho da aba Ajuda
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.helpTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        l10n.helpSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.accountButtonLabel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      context.go('/profile');
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: const Center(child: UserAvatarWidget(size: 36)),
                    ),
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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 14, 16, bottomSpace),
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.helpSearchPlaceholder,
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Limpar busca',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),

                // Chips horizontais de filtro de tópicos
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in categories) ...[
                        _TopicChip(
                          label: cat,
                          selected: _selectedCategory == cat,
                          onTap: () {
                            unawaited(HapticFeedback.selectionClick());
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                        if (cat != categories.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  l10n.faqSectionTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),

                if (filteredFaqs.isEmpty)
                  AppEmptyState(
                    icon: LucideIcons.circleHelp,
                    title: 'Nenhum resultado para "$_query"',
                    subtitle: 'Limpe a busca ou fale com nossa equipe.',
                    actionLabel: 'Limpar filtro',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedCategory = 'Todos';
                      });
                    },
                  )
                else
                  for (final item in filteredFaqs) ...[
                    _FaqAccordionCard(
                      key: ValueKey(item.id),
                      item: item,
                      expanded: _expandedIds.contains(item.id),
                      onToggle: () {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() {
                          if (_expandedIds.contains(item.id)) {
                            _expandedIds.remove(item.id);
                          } else {
                            _expandedIds.add(item.id);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                  ],

                const SizedBox(height: 10),

                // Card de atendimento direto pelo WhatsApp
                Container(
                  padding: const EdgeInsets.all(18),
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
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: tokens.successSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              LucideIcons.messageCircle,
                              size: 20,
                              color: tokens.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.needSupportTitle,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.needSupportDesc,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: l10n.talkWhatsappButton,
                        icon: LucideIcons.messageCircle,
                        variant: AppButtonVariant.secondary,
                        fullWidth: true,
                        onPressed: () =>
                            unawaited(_openWhatsapp(tenant.supportWhatsapp)),
                      ),
                    ],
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

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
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
            child: Align(
              widthFactor: 1,
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : AppMotion.micro,
                curve: AppMotion.easeOutStrong,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? tokens.brandPrimary : tokens.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? tokens.brandPrimary : tokens.hairline,
                  ),
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color:
                            selected ? tokens.onBrandPrimary : tokens.inkPrimary,
                        fontWeight: FontWeight.w700,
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

class _FaqAccordionCard extends StatelessWidget {
  const _FaqAccordionCard({
    super.key,
    required this.item,
    required this.expanded,
    required this.onToggle,
  });

  final _FaqItem item;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: item.question,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.question,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0.0,
                          duration: reduceMotion
                              ? Duration.zero
                              : AppMotion.micro,
                          curve: AppMotion.easeOutStrong,
                          child: Icon(
                            LucideIcons.chevronDown,
                            size: 18,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                item.answer,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            sizeCurve: AppMotion.easeOutStrong,
            firstCurve: AppMotion.easeOutStrong,
            secondCurve: AppMotion.easeOutStrong,
            duration: reduceMotion
                ? Duration.zero
                : AppMotion.micro,
          ),
        ],
      ),
    );
  }
}
