# 🎨 RotaFlow Design System Specification (`DESIGN.md`)
## Arquétipo Visual: Immersive Marketplace & Mobility (Padrão SuperRap Benchmark)

---

## 1. Visual Theme & Product Atmosphere
O **RotaFlow** adota o **Padrão SuperRap Benchmark** sobre a arquitetura visual **Porcelain + Navy + Laranja Calibrado**. A interface prioriza legibilidade imediata em movimento (terminais rodoviários, luz solar intensa ou viagens noturnas), eliminando ruído visual, glows neon e jargão técnico.

---

## 2. Color Palette & Semantic Tokens (WCAG AA)

### Light Theme (Porcelain High-Contrast)
| Token | Hex | Contraste / Papel |
|:------|:----|:------------------|
| `canvas` | `#F6F7FB` | Fundo principal Porcelain suave |
| `surface` | `#FFFFFF` | Cartões, formulários, bilhete e modais |
| `surfaceMuted` | `#EEF1F7` | Superfícies secundárias, chips inativos, cabeçalhos suaves |
| `brandPrimary` | `#10243A` | Azul Navy institucional (Hero, Faixa do Bilhete, Cabeçalho Drawer) |
| `brandSecondary` | `#173D59` | Azul Navy médio para variações institucionais |
| `accent` | `#F28C38` | Laranja RotaFlow (detalhes da marca sobre superfícies escuras) |
| `accentCta` | `#C2410C` | Laranja calibrado para botões primários com texto branco (5.18:1) |
| `accentText` | `#B84A06` | Laranja calibrado para rótulos e links sobre branco (5.63:1) |
| `inkPrimary` | `#0F172A` | Texto principal Slate 900 |
| `inkMuted` | `#3E4C5E` | Texto secundário, rótulos de apoio |
| `hairline` | `#E2E8F0` | Divisores finos e bordas de cards |
| `controlBorder` | `#475569` | Bordas de campos de formulário e botões outline |
| `success` / `successSurface` | `#047857` / `#ECFDF5` | Estados confirmados, Pix liquidado, economia |
| `warning` / `warningSurface` | `#B45309` / `#FFFBEB` | Retenção de cancelamento, expiração próxima |
| `danger` / `dangerSurface` | `#B91C1C` / `#FEF2F2` | Erros de validação, cancelamentos, alertas |

### Dark Theme (Composição Noturna Independente)
| Token | Hex | Papel |
|:------|:----|:------|
| `canvas` | `#0B0F17` | Fundo noturno profundo |
| `surface` | `#141923` | Superfície de cartões elevada por tom e hairline |
| `surfaceMuted` | `#1C2331` | Chips, campos internos e controles secundários |
| `accent` | `#FB923C` | Acentos e destaques ativos |
| `accentCta` | `#F28C38` | Botão primário com texto escuro `#0B0F17` (> 7.5:1) |
| `accentText` | `#FDBA74` | Links e destaques textuais em fundo escuro |
| `inkPrimary` | `#F8FAFC` | Texto principal luminoso controlado |
| `inkMuted` | `#94A3B8` | Metadados e subtítulos |
| `hairline` | `#1FFFFFFF` | Borda sutil 12% branco (substitui sombras em dark mode) |

---

## 3. Typography & Tabular Rules
- **Headings:** `Plus Jakarta Sans` (`w600`, `w700`, `w800`, tracking `-0.6` no `displaySmall`).
- **Body & Controls:** `Inter` (`w400`, `w500`, `w600`, `w700`).
- **Preloading:** `AppTheme.preloadFonts()` aguarda `GoogleFonts.pendingFonts([...])` no boot para evitar layout jump / FOUT.
- **Dígitos Tabulares Obrigatórios (`.tabular` / `FontFeature.tabularFigures()`):** Preços, horários de partida/chegada, durações, labels de poltronas (`01`..`44`), cronômetros de hold/Pix e CPF/telefone.
- **Escala Acessível:** `MediaQuery.textScalerOf(context).clamp(minScaleFactor: 0.90, maxScaleFactor: 1.35)` aplicado globalmente no `MaterialApp.builder`.

---

## 4. Layout, Ergonomia Mobile & Navegação
- **Edge-to-Edge Real:** `SystemUiMode.edgeToEdge`, listas respeitando `MediaQuery.viewPaddingOf(context).bottom` e cabeçalhos respeitando `viewPaddingOf(context).top`.
- **Tap Targets:** Mínimo estrito de **48×48dp** em botões, ícones de ação, chips de data/cupom, poltronas no mapa e itens do rodapé.
- **Footer Dock (`AppShellScaffold`):** Dock inferior animado (`< 600dp`) com 4 abas (`Início`, `Viagens` com badge vivo, `Ajuda`, `Conta`) e transição automática para `NavigationRail` (`>= 600dp`).
- **Resiliência QR Code:** Moldura permanente em branco puro (`Colors.white`) atrás do QR Code Pix e do Cartão de Embarque mesmo em Dark Mode, além de botão **Alto Brilho/Contraste** na tela do bilhete.
