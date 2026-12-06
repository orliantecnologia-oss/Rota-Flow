import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/exports.dart';
import '../../features/checkout/exports.dart';
import '../../features/help/exports.dart';
import '../../features/onboarding/exports.dart';
import '../../features/profile/exports.dart';
import '../../features/search/exports.dart';
import '../../features/seats/exports.dart';
import '../../features/tickets/exports.dart';
import '../../features/trip/exports.dart';
import '../theme/app_motion.dart';
import '../utils/date_sp_formatter.dart';
import '../widgets/app_shell_scaffold.dart';
import '../widgets/l10n_ext.dart';
import '../widgets/state_triad.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Provedor do roteador declarativo com StatefulShellRoute para preservação de estado entre abas.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: LoginScreen(
            redirectTo: state.uri.queryParameters['redirect'] ?? '/home',
          ),
        ),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),

      // Shell principal com 4 ramificações persistentes
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-trips',
                builder: (context, state) => const MyTripsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/help',
                builder: (context, state) => const HelpCenterScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Fluxo de compra e bilhete empilhado sobre o shell
      GoRoute(
        path: '/results',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final qp = state.uri.queryParameters;
          final fallbackDate = getSaoPauloDateKey(
            DateTime.now().toUtc().add(const Duration(days: 1)),
          );
          return _buildSlideFadePage(
            key: state.pageKey,
            child: ResultsScreen(
              originCity: qp['origin'] ?? 'Itaperuna',
              destinationCity: qp['destination'] ?? 'Rio de Janeiro',
              travelDateKey: qp['date'] ?? fallbackDate,
              passengersCount:
                  int.tryParse(qp['passengers'] ?? '1')?.clamp(1, 6) ?? 1,
            ),
          );
        },
      ),
      GoRoute(
        path: '/trips/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: TripDetailsScreen(
            tripId: state.pathParameters['id'] ?? '',
            passengersCount:
                int.tryParse(state.uri.queryParameters['passengers'] ?? '1')
                        ?.clamp(1, 6) ??
                    1,
          ),
        ),
      ),
      GoRoute(
        path: '/trips/:id/seats',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: SeatMapScreen(
            tripId: state.pathParameters['id'] ?? '',
            passengersCount:
                int.tryParse(state.uri.queryParameters['passengers'] ?? '1')
                        ?.clamp(1, 6) ??
                    1,
          ),
        ),
      ),
      GoRoute(
        path: '/checkout/passengers',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: const PassengersScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/summary',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: const SummaryScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/pix/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: PixPaymentScreen(
            reservationId: state.pathParameters['id'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/checkout/confirmed',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const ConfirmationScreen(),
        ),
      ),
      GoRoute(
        path: '/tickets/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: TicketScreen(
            ticketId: state.pathParameters['id'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/tickets/:id/cancel',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlideFadePage(
          key: state.pageKey,
          child: CancellationScreen(
            ticketId: state.pathParameters['id'] ?? '',
          ),
        ),
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = context.l10n;
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AppEmptyState(
              icon: Icons.explore_outlined,
              title: l10n.genericErrorWidgetTitle,
              subtitle: l10n.genericErrorWidgetAction,
              actionLabel: l10n.backToHomeButton,
              onAction: () => context.go('/home'),
            ),
          ),
        ),
      );
    },
  );
});

CustomTransitionPage<void> _buildSlideFadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: AppMotion.enter,
    reverseTransitionDuration: AppMotion.exit,
    transitionsBuilder: (context, animation, _, page) {
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      return AppMotion.gentleReveal(
        animation: animation,
        reduceMotion: reduceMotion,
        initialScale: 0.985,
        slideOffset: const Offset(0.035, 0),
        child: page,
      );
    },
  );
}

CustomTransitionPage<void> _buildFadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: AppMotion.enter,
    reverseTransitionDuration: AppMotion.exit,
    transitionsBuilder: (context, animation, _, page) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeOutStrong,
        ),
        child: page,
      );
    },
  );
}
