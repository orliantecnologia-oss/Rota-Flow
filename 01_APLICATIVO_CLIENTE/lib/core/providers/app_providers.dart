import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/booking_gateway.dart';
import '../domain/booking_models.dart';
import '../env/app_config.dart';
import '../network/result.dart';
import '../storage/local_prefs_service.dart';
import '../storage/secure_storage_service.dart';
import '../theme/app_tokens.dart';

/// Provedor da configuração tipada de ambiente carregada no boot.
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

/// Provedor de preferências locais (sobrescrito no `ProviderScope` após inicialização).
final localPrefsProvider = Provider<LocalPrefsService>((ref) {
  throw UnimplementedError('localPrefsProvider deve ser inicializado no boot.');
});

/// Provedor de armazenamento criptografado via Android Keystore.
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Fonte única da camada de dados (motor local ou remoto Supabase).
final bookingGatewayProvider = Provider<BookingGateway>((ref) {
  final config = ref.watch(appConfigProvider);
  return RotaFlowBookingGateway(config: config);
});

/// Configuração visual dinâmica do tenant ativo.
final tenantThemeConfigProvider = Provider<TenantThemeConfig>((ref) {
  return ref.watch(bookingGatewayProvider).getTenantConfig();
});

/// Controlador do modo de tema (Claro, Escuro ou Sistema) persistido localmente.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(localPrefsProvider).themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(localPrefsProvider).setThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// Controlador da sessão do passageiro atual + foto de perfil.
class AuthSessionController extends Notifier<PassengerAccount?> {
  @override
  PassengerAccount? build() {
    return ref.watch(bookingGatewayProvider).defaultUser;
  }

  Future<Result<PassengerAccount>> signIn(String identifier) async {
    final result = await ref.read(bookingGatewayProvider).signIn(identifier);
    if (result case Success<PassengerAccount>(:final value)) {
      state = value;
      await ref.read(secureStorageProvider).write(
            SecureStorageKeys.sessionToken,
            'rf_session_${value.id}',
          );
    }
    return result;
  }

  Future<Result<PassengerAccount>> register({
    required String fullName,
    required String cpf,
    required String email,
    required String phone,
  }) async {
    final result = await ref.read(bookingGatewayProvider).registerUser(
          fullName: fullName,
          cpf: cpf,
          email: email,
          phone: phone,
        );
    if (result case Success<PassengerAccount>(:final value)) {
      state = value;
      await ref.read(secureStorageProvider).write(
            SecureStorageKeys.sessionToken,
            'rf_session_${value.id}',
          );
    }
    return result;
  }

  void signInQuickDefault() {
    state = ref.read(bookingGatewayProvider).defaultUser;
  }

  Future<void> signOut() async {
    state = null;
    await ref.read(secureStorageProvider).clearSession();
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionController, PassengerAccount?>(
  AuthSessionController.new,
);

/// Controlador do caminho local da foto de perfil (Câmera ou Galeria).
class AvatarPathController extends Notifier<String?> {
  @override
  String? build() => ref.watch(localPrefsProvider).avatarPath;

  Future<void> updateAvatarPath(String? path) async {
    state = path;
    await ref.read(localPrefsProvider).setAvatarPath(path);
  }
}

final avatarPathProvider = NotifierProvider<AvatarPathController, String?>(
  AvatarPathController.new,
);

/// Lista reativa das passagens do usuário, atualizada após emissão ou cancelamento.
class MyTicketsController extends AsyncNotifier<List<TicketRecord>> {
  @override
  Future<List<TicketRecord>> build() async {
    final res = await ref.watch(bookingGatewayProvider).listMyTickets();
    return switch (res) {
      Success<List<TicketRecord>>(:final value) => value,
      FailureResult<List<TicketRecord>>(:final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

final myTicketsProvider =
    AsyncNotifierProvider<MyTicketsController, List<TicketRecord>>(
  MyTicketsController.new,
);

/// Quantidade de passagens válidas futuras para o badge vivo do rodapé.
final activeTicketsCountProvider = Provider<int>((ref) {
  final ticketsAsync = ref.watch(myTicketsProvider);
  final now = DateTime.now().toUtc();
  return ticketsAsync.maybeWhen(
    data: (tickets) => tickets
        .where((t) => t.status == TicketStatus.valid && t.departsAt.isAfter(now))
        .length,
    orElse: () => 0,
  );
});

/// Notificações dinâmicas derivadas das viagens e avisos reais do passageiro.
final notificationsProvider = Provider<List<AppNotificationItem>>((ref) {
  ref.watch(myTicketsProvider);
  return ref.read(bookingGatewayProvider).listNotifications();
});
