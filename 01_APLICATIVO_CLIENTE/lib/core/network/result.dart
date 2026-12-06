import 'package:flutter/foundation.dart';

/// Erro de domínio ou comunicação traduzido em mensagem amigável ao usuário.
@immutable
class AppFailure implements Exception {
  const AppFailure({
    required this.message,
    this.code = 'unexpected_error',
  });

  /// Mensagem humanizada segura para exibição na interface.
  final String message;

  /// Código interno para rastreio sem exposição técnica na UI.
  final String code;

  @override
  String toString() => message;
}

/// Resultado tipado para operações falíveis sem `try/catch` solto na camada de UI.
sealed class Result<T> {
  const Result();

  /// Executa [onSuccess] ou [onFailure] de forma exaustiva.
  R when<R>({
    required R Function(T value) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final value) => onSuccess(value),
      FailureResult<T>(:final failure) => onFailure(failure),
    };
  }
}

/// Representa o sucesso de uma operação retornando [value].
final class Success<T> extends Result<T> {
  const Success(this.value);

  /// Dado retornado pela operação.
  final T value;
}

/// Representa a falha de uma operação contendo [failure].
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  /// Falha amigável associada à operação.
  final AppFailure failure;
}
