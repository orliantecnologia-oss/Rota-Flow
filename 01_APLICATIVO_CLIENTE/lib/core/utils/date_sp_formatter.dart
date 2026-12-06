import 'package:intl/intl.dart';

/// Converte um instante UTC para o fuso oficial de Brasília (`America/Sao_Paulo`, UTC-3).
DateTime toSaoPauloWallTime(DateTime utcOrLocal) {
  final utc = utcOrLocal.toUtc();
  return utc.subtract(const Duration(hours: 3));
}

/// Converte um horário local de parede de São Paulo (`YYYY-MM-DD HH:mm`) para UTC.
DateTime fromSaoPauloWallTimeToUtc(int year, int month, int day, int hour, int minute) {
  return DateTime.utc(year, month, day, hour + 3, minute);
}

final DateFormat _timeFormat = DateFormat('HH:mm', 'pt_BR');
final DateFormat _dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');
final DateFormat _longDateFormat = DateFormat("d 'de' MMMM", 'pt_BR');
final DateFormat _weekdayFormat = DateFormat('EEEE', 'pt_BR');
final DateFormat _keyFormat = DateFormat('yyyy-MM-dd');

/// Formata horário no padrão `HH:mm` em `America/Sao_Paulo`.
String formatTimeSp(DateTime instant) => _timeFormat.format(toSaoPauloWallTime(instant));

/// Formata data no padrão `dd/MM/yyyy` em `America/Sao_Paulo`.
String formatDateSp(DateTime instant) => _dateFormat.format(toSaoPauloWallTime(instant));

/// Formata data por extenso (`12 de dezembro`) em `America/Sao_Paulo`.
String formatLongDateSp(DateTime instant) => _longDateFormat.format(toSaoPauloWallTime(instant));

/// Formata dia da semana capitalizado em português (`Sábado`).
String formatWeekdaySp(DateTime instant) {
  final raw = _weekdayFormat.format(toSaoPauloWallTime(instant));
  if (raw.isEmpty) return raw;
  return raw[0].toUpperCase() + raw.substring(1);
}

/// Retorna a chave canônica `YYYY-MM-DD` no fuso `America/Sao_Paulo`.
String getSaoPauloDateKey(DateTime instant) => _keyFormat.format(toSaoPauloWallTime(instant));

/// Formata duração em minutos para string legível (`4h 30min`, `2h`, `45min`).
String formatDurationMinutes(int minutes) {
  final safe = minutes < 0 ? 0 : minutes;
  final h = safe ~/ 60;
  final m = safe % 60;
  if (h == 0) return '${m}min';
  if (m == 0) return '${h}h';
  return '${h}h ${m.toString().padLeft(2, '0')}min';
}
