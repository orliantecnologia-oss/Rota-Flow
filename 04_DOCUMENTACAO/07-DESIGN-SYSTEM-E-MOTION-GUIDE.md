# 🎬 Design System & Motion Guide — RotaFlow

---

## 1. Catálogo de Motion Implementado (Respeitando `disableAnimationsOf`)

| Superfície / Interação | Mecanismo | Duração / Curva | Acessibilidade |
|:-----------------------|:----------|:----------------|:---------------|
| **AppPressable** | `AnimatedScale` (`1.0` → `0.96` ao pressionar) | `140ms`, `Curves.easeOutCubic` | `Duration.zero` quando `disableAnimationsOf(context)` ativo; alvo >= 48×48dp |
| **Footer Dock** (`AppShellScaffold`) | `AnimatedContainer` nos itens ativos + badge numérico dinâmico | `220ms`, `Curves.easeOutCubic` | `Duration.zero` em movimento reduzido; `Semantics(selected: ...)` |
| **Carrossel Hero** (`PromoHeroCarousel`) | `Timer.periodic(5s)` + pausa ao arrastar + `PageController` | `5s` intervalo | Pausa automática se `disableAnimationsOf(context)` estiver ativo |
| **Destinos Populares** (`ContinuousDestinationSlider`) | Rolagem horizontal com `HorizontalEdgeFade` + botões táteis | `300ms`, `Curves.easeOutCubic` | Fade de continuidade na borda direita via `ShaderMask` |
| **Mapa de Poltronas** (`SeatMapScreen`) | `AnimatedContainer` nos estados de seleção e acessibilidade | `160ms`, `Curves.easeOutCubic` | Multi-sinal (borda, cor, ícone `ban`/`x`/`accessibility`) |
| **FAQ Expandido** (`HelpCenterScreen`) | `AnimatedCrossFade` entre recolhido e resposta | `220ms` | `Duration.zero` em movimento reduzido |
| **Celebração Peak-End** (`ConfirmationScreen`) | `ScaleTransition` no emblema de confirmação + `HapticFeedback.mediumImpact` | `520ms`, `Curves.easeOutBack` | `AlwaysStoppedAnimation(1.0)` em movimento reduzido |
| **Loading Triade** (`AppSkeletonCards`) | `Skeletonizer` 3.0 sobre cartões de proporção real | Contínuo | Sem layout shift na transição para dados reais |

---

## 2. Feedback Háptico Padronizado
- `HapticFeedback.lightImpact()`: navegação entre abas do Dock, abrir gaveta lateral, abrir modais/planilhas, copiar código Pix, compartilhar viagem/bilhete.
- `HapticFeedback.selectionClick()`: troca de filtros, escolha de poltrona, seletor de tema (`Sistema`/`Claro`/`Escuro`), switch "mesmo comprador", aceite de regras.
- `HapticFeedback.mediumImpact()`: avançar etapas críticas do checkout (`Continuar`, confirmar pagamento, salvar bilhete, login rápido, cancelar passagem).
- `HapticFeedback.heavyImpact()`: erros de validação e conflitos de poltrona.
