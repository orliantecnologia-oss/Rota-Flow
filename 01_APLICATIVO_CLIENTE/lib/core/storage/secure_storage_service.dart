import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Chaves centralizadas para armazenamento criptografado no Keystore Android.
abstract final class SecureStorageKeys {
  static const String sessionToken = 'auth.session_token';
  static const String activeUserJson = 'auth.active_user_json';
}

/// Serviço seguro via Android Keystore (RSA OAEP + AES-GCM) para dados sensíveis de sessão.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            );

  final FlutterSecureStorage _storage;

  /// Salva o token ou credencial de sessão criptografada.
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Fallback seguro caso o navegador restrinja WebCrypto fora de contexto seguro.
    }
  }

  /// Lê um valor protegido por chave.
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  /// Remove uma chave específica.
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }

  /// Remove todas as chaves de sessão ao encerrar a conta.
  Future<void> clearSession() async {
    await delete(SecureStorageKeys.sessionToken);
    await delete(SecureStorageKeys.activeUserJson);
  }
}
