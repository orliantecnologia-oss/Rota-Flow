# 🏗️ Arquitetura do Sistema — RotaFlow Flutter Android

---

## 1. Visão Geral e Stack
- **Cliente Mobile:** Flutter 3.x / Dart 3.x (Android SDK `minSdk 23`), organizado em **Feature-First Clean Architecture**.
- **Gerenciamento de Estado & DI:** `flutter_riverpod 3.x` (`NotifierProvider`, `AsyncNotifierProvider`, `FutureProvider.autoDispose`).
- **Roteamento:** `go_router` com `StatefulShellRoute.indexedStack` (4 abas persistentes) + pilha raiz sobreposta ao dock.
- **Modelos Imutáveis & Serialização:** `freezed` + `json_serializable` (valores monetários exclusivamente em **centavos inteiros**; horários UTC convertidos para `America/Sao_Paulo`).
- **Armazenamento & Segurança:**
  - `flutter_secure_storage` (Android Keystore AES-GCM/RSA OAEP) para sessão.
  - `shared_preferences` para preferências de tema (`Sistema`, `Claro`, `Escuro`), onboarding e caminho local de avatar.
  - ProGuard / R8 ativado em release (`isMinifyEnabled = true`, `isShrinkResources = true`) + `--obfuscate`.

---

## 2. Organização Feature-First (`01_APLICATIVO_CLIENTE/lib/`)
```text
lib/
├── app.dart                 -> MaterialApp.router, Tema Light/Dark, Locale PT-BR, TextScaler [0.90..1.35]
├── main.dart                -> Boot edge-to-edge, preloadFonts, ErrorWidget.builder, SharedPreferences
├── core/
│   ├── data/                -> LocalBookingEngine e RotaFlowBookingGateway (Result pattern)
│   ├── domain/              -> Entidades Freezed (TripSummary, TripSeat, ReservationRecord, TicketRecord...)
│   ├── env/                 -> AppConfig (development, staging, production via dart-define-from-file)
│   ├── network/             -> Sealed Result<T> e AppFailure
│   ├── providers/           -> Providers globais, sessão, tickets e CheckoutSessionController
│   ├── router/              -> appRouterProvider (17 rotas integradas)
│   ├── storage/             -> SecureStorageService e LocalPrefsService
│   ├── theme/               -> AppBrandTokens & AppTheme (WCAG AA)
│   ├── utils/               -> CpfValidator, MoneyFormatter, DateSpFormatter, Tabular extension
│   └── widgets/             -> AppPressable, AppButton, AppShellScaffold, Drawer, Stepper, AvatarPicker...
└── features/
    ├── auth/                -> LoginScreen, RegisterScreen
    ├── checkout/            -> PassengersScreen, SummaryScreen, PixPaymentScreen, ConfirmationScreen
    ├── help/                -> HelpCenterScreen (busca, tópicos, FAQ, WhatsApp)
    ├── onboarding/          -> SplashScreen, OnboardingScreen (3 etapas)
    ├── profile/             -> ProfileScreen (foto Câmera/Galeria, tema, dados LGPD, versão)
    ├── search/              -> HomeScreen, ResultsScreen, SearchController, TripCard
    ├── seats/               -> SeatMapScreen (Van 15, Micro 28, Ônibus 44)
    ├── tickets/             -> MyTripsScreen (Próximas/Concluídas/Canceladas), TicketScreen, CancellationScreen
    └── trip/                -> TripDetailsScreen (paradas, comodidades, regras)
```

---

## 3. Fluxo Transacional de Compra e Cancelamento
1. **Seleção de Poltronas (`SeatMapScreen`):** `holdSeats()` realiza bloqueio atômico por 10 minutos com contagem regressiva (`HoldCountdownBadge`).
2. **Passageiros (`PassengersScreen`):** Preenchimento nominal com validação real dos dígitos verificadores de CPF (`isValidCpf`).
3. **Resumo & Cupom (`SummaryScreen`):** Cupons configuráveis (`ROTA10`, `BEMVINDO`) calculados em centavos inteiros; criação de reserva com `idempotencyKey` UUID v4.
4. **Pix (`PixPaymentScreen`):** QR Code em alto contraste (moldura branca permanente), copia e cola no clipboard e liquidação idempotente emitindo bilhetes assinados (`RF.SIGNED.*`).
5. **Bilhete & Cancelamento (`TicketScreen` / `CancellationScreen`):** Política transparente (estorno integral >= 24h; retenção de 20% entre 24h e 2h; bloqueio < 2h) com liberação imediata da poltrona ao estoque.
