import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';
import '../controllers/search_controller.dart';

/// Tela inicial principal seguindo o Padrão SuperRap Benchmark:
/// Header limpo (Hambúrguer + Marca + Notificações + Avatar) -> Saudação ->
/// Card de Busca -> Carrossel Hero 5s -> Carrossel Contínuo de Destinos -> Próxima Viagem.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _formError;
  bool _swapping = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openCityPicker({
    required String title,
    required String currentCity,
    required ValueChanged<String> onSelected,
  }) {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final citiesAsync = ref.read(availableCitiesProvider);
          final cities = citiesAsync.value ??
              const [
                'Arraial do Cabo',
                'Belo Horizonte',
                'Búzios',
                'Cabo Frio',
                'Campos dos Goytacazes',
                'Itaperuna',
                'Juiz de Fora',
                'Macaé',
                'Niterói',
                'Rio das Ostras',
                'Rio de Janeiro',
                'São Paulo',
                'Vitória',
              ];
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(sheetCtx).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: cities.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final city = cities[index];
                        final selected = city == currentCity;
                        return ListTile(
                          minTileHeight: 48,
                          leading: Icon(
                            LucideIcons.mapPin,
                            size: 18,
                            color: selected
                                ? sheetCtx.tokens.accentText
                                : sheetCtx.tokens.inkMuted,
                          ),
                          title: Text(
                            city,
                            style: Theme.of(sheetCtx)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                          trailing: selected
                              ? Icon(
                                  LucideIcons.check,
                                  size: 18,
                                  color: sheetCtx.tokens.accentText,
                                )
                              : null,
                          onTap: () {
                            unawaited(HapticFeedback.selectionClick());
                            onSelected(city);
                            Navigator.of(sheetCtx).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickTravelDate(SearchQueryState query) async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(HapticFeedback.selectionClick());

    final spToday = toSaoPauloWallTime(DateTime.now().toUtc());
    final firstDate = DateTime(spToday.year, spToday.month, spToday.day);
    final lastDate = firstDate.add(const Duration(days: 60));

    final parts = query.travelDateKey.split('-');
    var initial = firstDate.add(const Duration(days: 1));
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        final candidate = DateTime(y, m, d);
        if (!candidate.isBefore(firstDate) && !candidate.isAfter(lastDate)) {
          initial = candidate;
        }
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null && mounted) {
      final key =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      ref.read(searchFormProvider.notifier).setTravelDateKey(key);
    }
  }

  void _pickPassengers(int currentCount) {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          final tokens = sheetCtx.tokens;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.passengersLabel,
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  for (var n = 1; n <= 5; n++)
                    ListTile(
                      minTileHeight: 48,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(tokens.controlRadius),
                      ),
                      leading: Icon(
                        LucideIcons.users,
                        size: 18,
                        color: n == currentCount
                            ? tokens.accentText
                            : tokens.inkMuted,
                      ),
                      title: Text(
                        n == 1
                            ? l10n.passengerSingular
                            : l10n.passengerPlural(n),
                      ),
                      trailing: n == currentCount
                          ? Icon(LucideIcons.check, color: tokens.accentText)
                          : null,
                      onTap: () {
                        unawaited(HapticFeedback.selectionClick());
                        ref
                            .read(searchFormProvider.notifier)
                            .setPassengersCount(n);
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openNotificationsSheet(List<AppNotificationItem> items) {
    unawaited(
      showCraftBottomSheet<void>(
        context: context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          final tokens = sheetCtx.tokens;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.notificationsTitle,
                    style: Theme.of(sheetCtx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        l10n.notificationsEmpty,
                        style: Theme.of(sheetCtx).textTheme.bodyMedium,
                      ),
                    )
                  else
                    for (final item in items)
                      ListTile(
                        minTileHeight: 56,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(tokens.controlRadius),
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: tokens.successSurface,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.ticket,
                            size: 18,
                            color: tokens.success,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: Theme.of(sheetCtx).textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          item.body,
                          style: Theme.of(sheetCtx).textTheme.bodySmall,
                        ),
                        onTap: item.ticketId == null
                            ? null
                            : () {
                                Navigator.of(sheetCtx).pop();
                                unawaited(
                                  context.push('/tickets/${item.ticketId}'),
                                );
                              },
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _executeSearch(SearchQueryState query) {
    if (query.originCity.trim().toLowerCase() ==
        query.destinationCity.trim().toLowerCase()) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _formError = context.l10n.sameOriginDestError);
      return;
    }
    setState(() => _formError = null);
    unawaited(HapticFeedback.mediumImpact());
    final uri = Uri(
      path: '/results',
      queryParameters: {
        'origin': query.originCity,
        'destination': query.destinationCity,
        'date': query.travelDateKey,
        'passengers': '${query.passengersCount}',
      },
    );
    unawaited(context.push(uri.toString()));
  }

  void _quickSearch(String origin, String destination, SearchQueryState query) {
    ref.read(searchFormProvider.notifier).setOrigin(origin);
    ref.read(searchFormProvider.notifier).setDestination(destination);
    final updated = query.copyWith(
      originCity: origin,
      destinationCity: destination,
    );
    _executeSearch(updated);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shellScrollToTopTickProvider, (_, _) {
      if (_scrollController.hasClients) {
        if (MediaQuery.disableAnimationsOf(context)) {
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

    final tokens = context.tokens;
    final l10n = context.l10n;
    final user = ref.watch(authSessionProvider);
    final query = ref.watch(searchFormProvider);
    final ticketsAsync = ref.watch(myTicketsProvider);
    final notifications = ref.watch(notificationsProvider);
    final gateway = ref.watch(bookingGatewayProvider);
    final banners = gateway.getPromoBanners();
    final destinations = gateway.getPopularDestinations();

    final firstName =
        user != null && user.fullName.trim().isNotEmpty
            ? user.fullName.trim().split(' ').first
            : l10n.visitorName;

    final todayKey = getSaoPauloDateKey(DateTime.now().toUtc());
    final tomorrowKey =
        getSaoPauloDateKey(DateTime.now().toUtc().add(const Duration(days: 1)));

    TicketRecord? nextTicket;
    final now = DateTime.now().toUtc();
    ticketsAsync.whenData((list) {
      for (final t in list) {
        if (t.status == TicketStatus.valid && t.departsAt.isAfter(now)) {
          nextTicket = t;
          break;
        }
      }
    });

    final displayDate = _formatKeyBr(query.travelDateKey);
    final bottomSpace = MediaQuery.viewPaddingOf(context).bottom + 104;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PrimaryScrollController(
        controller: _scrollController,
        child: Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: bottomSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabeçalho curvo Navy + Saudação + Card Flutuante
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF10243A),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(28),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.24,
                              child: Image.asset(
                                'assets/images/banana-bus-hero.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(0xFF10243A).withValues(alpha: 0.72),
                                    const Color(0xFF10243A).withValues(alpha: 0.35),
                                    const Color(0xFF10243A).withValues(alpha: 0.85),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          CraftResponsiveWidth(
                            maxWidth: 880,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                12,
                                MediaQuery.viewPaddingOf(context).top + 8,
                                12,
                                86,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              // Top App Bar limpo (Hambúrguer + Marca + Sino + Avatar)
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Builder(
                                          builder: (scaffoldCtx) => IconButton(
                                            onPressed: () {
                                              unawaited(
                                                HapticFeedback.lightImpact(),
                                              );
                                              Scaffold.maybeOf(scaffoldCtx)
                                                  ?.openDrawer();
                                            },
                                            tooltip: l10n.drawerOpenMenuLabel,
                                            constraints: const BoxConstraints(
                                              minWidth: 48,
                                              minHeight: 48,
                                            ),
                                            icon: const Icon(
                                              LucideIcons.menu,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: RotaFlowLogo(
                                              variant:
                                                  RotaFlowLogoVariant.light,
                                              size: RotaFlowLogoSize.sm,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          IconButton(
                                            onPressed: () =>
                                                _openNotificationsSheet(
                                              notifications,
                                            ),
                                            tooltip:
                                                l10n.notificationsButtonLabel,
                                            constraints: const BoxConstraints(
                                              minWidth: 48,
                                              minHeight: 48,
                                            ),
                                            icon: const Icon(
                                              LucideIcons.bell,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                          if (notifications.isNotEmpty)
                                            Positioned(
                                              right: 8,
                                              top: 8,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 5,
                                                  vertical: 1,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFF28C38),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Text(
                                                  '${notifications.length}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF10243A),
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                  ).tabular,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(width: 2),
                                      AppPressable(
                                        onTap: () {
                                          context.go(
                                            user != null
                                                ? '/profile'
                                                : '/login',
                                          );
                                        },
                                        semanticLabel: l10n.accountButtonLabel,
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: UserAvatarWidget(
                                            size: 40,
                                            backgroundColor: Colors.white,
                                            foregroundColor: Color(0xFF10243A),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.greetingHello(firstName),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: const Color(0xFFE2E8F0),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text.rich(
                                      TextSpan(
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall
                                            ?.copyWith(color: Colors.white),
                                        children: [
                                          TextSpan(
                                            text: l10n.homeHeroTitleStart,
                                          ),
                                          TextSpan(
                                            text: l10n.homeHeroTitleHighlight,
                                            style: const TextStyle(
                                              color: Color(0xFFF28C38),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.homeHeroSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: const Color(0xFFCBD5E1),
                                          ),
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
                ),
                ],
              ),

                // Card Flutuante de Busca sobreposto ao Hero
                Transform.translate(
                  offset: const Offset(0, -56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CraftResponsiveWidth(
                      maxWidth: 880,
                      child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        border: Border.all(color: tokens.hairline),
                        boxShadow: tokens.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.search,
                                size: 17,
                                color: tokens.accentText,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.homeSearchHeader,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Origem e Destino com botão Inverter
                          Stack(
                            alignment: Alignment.centerRight,
                            children: [
                              Column(
                                children: [
                                  _PickerFieldBox(
                                    icon: LucideIcons.mapPin,
                                    iconColor: tokens.inkPrimary,
                                    label: l10n.originLabel,
                                    value: query.originCity,
                                    rightPadding: 54,
                                    onTap: () => _openCityPicker(
                                      title: l10n.originLabel,
                                      currentCity: query.originCity,
                                      onSelected: (city) {
                                        setState(() => _formError = null);
                                        ref
                                            .read(searchFormProvider.notifier)
                                            .setOrigin(city);
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _PickerFieldBox(
                                    icon: LucideIcons.mapPin,
                                    iconColor: tokens.accentText,
                                    label: l10n.destinationLabel,
                                    value: query.destinationCity,
                                    rightPadding: 54,
                                    onTap: () => _openCityPicker(
                                      title: l10n.destinationLabel,
                                      currentCity: query.destinationCity,
                                      onSelected: (city) {
                                        setState(() => _formError = null);
                                        ref
                                            .read(searchFormProvider.notifier)
                                            .setDestination(city);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                right: 8,
                                child: Semantics(
                                  button: true,
                                  label: l10n.swapCitiesLabel,
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        unawaited(HapticFeedback.selectionClick());
                                        setState(() {
                                          _formError = null;
                                          _swapping = !_swapping;
                                        });
                                        ref
                                            .read(searchFormProvider.notifier)
                                            .swapCities();
                                      },
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minWidth: 48,
                                          minHeight: 48,
                                        ),
                                        child: Center(
                                          child: AnimatedRotation(
                                            turns: _swapping ? 0.5 : 0.0,
                                            duration: MediaQuery
                                                    .disableAnimationsOf(context)
                                                ? Duration.zero
                                                : AppMotion.micro,
                                            curve: AppMotion.easeOutStrong,
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: tokens.surface,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: tokens.controlBorder,
                                                ),
                                                boxShadow: tokens.cardShadow,
                                              ),
                                              child: Icon(
                                                LucideIcons.arrowUpDown,
                                                size: 16,
                                                color: tokens.inkPrimary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Atalhos rápidos Hoje / Amanhã
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _DateQuickChip(
                                label: l10n.todayChip,
                                selected: query.travelDateKey == todayKey,
                                onTap: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  ref
                                      .read(searchFormProvider.notifier)
                                      .setTravelDateKey(todayKey);
                                },
                              ),
                              _DateQuickChip(
                                label: l10n.tomorrowChip,
                                selected: query.travelDateKey == tomorrowKey,
                                onTap: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  ref
                                      .read(searchFormProvider.notifier)
                                      .setTravelDateKey(tomorrowKey);
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Data & Passageiros responsivos (empilha automaticamente em larguras estreitas/1.35x)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final textScale =
                                  MediaQuery.textScalerOf(context).scale(1.0);
                              final stackCols =
                                  constraints.maxWidth < 290 && textScale > 1.15;

                              final dateWidget = _PickerFieldBox(
                                icon: LucideIcons.calendar,
                                iconColor: tokens.inkPrimary,
                                label: l10n.travelDateLabel,
                                value: displayDate,
                                tabular: true,
                                onTap: () => _pickTravelDate(query),
                              );

                              final paxWidget = _PickerFieldBox(
                                icon: LucideIcons.users,
                                iconColor: tokens.inkPrimary,
                                label: l10n.passengersLabel,
                                value: query.passengersCount == 1
                                    ? l10n.passengerSingular
                                    : l10n
                                        .passengerPlural(query.passengersCount),
                                tabular: true,
                                onTap: () =>
                                    _pickPassengers(query.passengersCount),
                              );

                              if (stackCols) {
                                return Column(
                                  children: [
                                    dateWidget,
                                    const SizedBox(height: 10),
                                    paxWidget,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  Expanded(child: dateWidget),
                                  const SizedBox(width: 10),
                                  Expanded(child: paxWidget),
                                ],
                              );
                            },
                          ),

                          if (_formError != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _formError!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: tokens.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],

                          const SizedBox(height: 14),
                          AppButton(
                            label: l10n.searchTripsCta,
                            icon: LucideIcons.search,
                            fullWidth: true,
                            onPressed: () => _executeSearch(query),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ),
                ),

                // Carrossel Hero dinâmico (5s configurável)
                Transform.translate(
                  offset: const Offset(0, -34),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CraftResponsiveWidth(
                      maxWidth: 880,
                      child: PromoHeroCarousel(
                        banners: banners,
                        onBannerTap: (b) =>
                            _quickSearch(b.originCity, b.destinationCity, query),
                      ),
                    ),
                  ),
                ),

                // Carrossel contínuo de Destinos Populares com HorizontalEdgeFade
                Transform.translate(
                  offset: const Offset(0, -14),
                  child: CraftResponsiveWidth(
                    maxWidth: 880,
                    child: ContinuousDestinationSlider(
                      destinations: destinations,
                      onSelect: (dest) =>
                          _quickSearch(dest.originCity, dest.city, query),
                    ),
                  ),
                ),

                // Sua próxima viagem
                CraftResponsiveWidth(
                  maxWidth: 880,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.nextTripTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/my-trips'),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              foregroundColor: tokens.accentText,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.seeAllLabel),
                                const SizedBox(width: 2),
                                const Icon(LucideIcons.chevronRight, size: 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (nextTicket != null)
                        _NextTripCard(
                          ticket: nextTicket!,
                          onOpen: () => unawaited(
                            context.push('/tickets/${nextTicket!.id}'),
                          ),
                        )
                      else
                        AppEmptyState(
                          icon: LucideIcons.ticket,
                          title: l10n.noScheduledTripTitle,
                          subtitle: l10n.noScheduledTripSubtitle,
                        ),
                    ],
                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatKeyBr(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return key;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

class _PickerFieldBox extends StatelessWidget {
  const _PickerFieldBox({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
    this.rightPadding = 12,
    this.tabular = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final double rightPadding;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final valStyle = Theme.of(context).textTheme.titleSmall;

    return AppPressable(
      onTap: onTap,
      haptic: false,
      semanticLabel: '$label: $value',
      minSize: const BoxConstraints(minHeight: 54),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: EdgeInsets.fromLTRB(12, 9, rightPadding, 9),
        decoration: BoxDecoration(
          color: tokens.surfaceMuted,
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tabular ? valStyle?.tabular : valStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateQuickChip extends StatelessWidget {
  const _DateQuickChip({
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
      child: ExcludeSemantics(
        child: AppPressable(
          onTap: onTap,
          haptic: false,
          semanticLabel: label,
          minSize: const BoxConstraints(minHeight: 48, minWidth: 76),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : AppMotion.micro,
            curve: AppMotion.easeOutStrong,
            constraints: const BoxConstraints(minHeight: 48, minWidth: 76),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? tokens.brandPrimary : tokens.surfaceMuted,
              borderRadius: BorderRadius.circular(tokens.pillRadius),
              border: Border.all(
                color: selected ? tokens.brandPrimary : tokens.hairline,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color:
                            selected ? tokens.onBrandPrimary : tokens.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextTripCard extends StatelessWidget {
  const _NextTripCard({
    required this.ticket,
    required this.onOpen,
  });

  final TicketRecord ticket;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return AppPressable(
      onTap: onOpen,
      pressScale: 0.985,
      hoverBorderRadius: tokens.cardRadius,
      hoverBorderColor: tokens.accentCta.withValues(alpha: 0.45),
      semanticLabel:
          '${l10n.nextTripTitle}: ${ticket.originCity} para ${ticket.destinationCity}, '
          '${formatDateSp(ticket.departsAt)} às ${formatTimeSp(ticket.departsAt)}, '
          '${l10n.seatLabelShort(ticket.seatLabel)}. ${l10n.seeTicketButton}',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          border: Border.all(color: tokens.hairline),
          boxShadow: tokens.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 78,
              height: 78,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/banana-bus-hero.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${ticket.originCity} → ${ticket.destinationCity}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.successSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.pillRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.circleCheck,
                              size: 12,
                              color: tokens.success,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.statusConfirmed,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: tokens.success,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.calendar,
                            size: 12,
                            color: tokens.inkMuted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              formatDateSp(ticket.departsAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  Theme.of(context).textTheme.bodySmall?.tabular,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.clock,
                            size: 12,
                            color: tokens.inkMuted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              formatTimeSp(ticket.departsAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  Theme.of(context).textTheme.bodySmall?.tabular,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        l10n.seatLabelShort(ticket.seatLabel),
                        style: Theme.of(context).textTheme.bodySmall?.tabular,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IgnorePointer(
                      child: AppButton(
                        label: l10n.seeTicketButton,
                        trailingIcon: LucideIcons.chevronRight,
                        variant: AppButtonVariant.outline,
                        compact: true,
                        onPressed: onOpen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
