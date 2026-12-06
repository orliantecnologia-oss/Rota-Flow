import 'package:flutter/services.dart';

/// Remove qualquer caractere não numérico de um CPF, limitando a 11 dígitos.
String cleanCpf(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.length > 11 ? digits.substring(0, 11) : digits;
}

/// Valida os dígitos verificadores de um CPF brasileiro.
bool isValidCpf(String rawCpf) {
  final cpf = cleanCpf(rawCpf);
  if (cpf.length != 11) return false;
  if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) return false;

  final digits = cpf.split('').map(int.parse).toList(growable: false);

  var sum = 0;
  for (var i = 0; i < 9; i++) {
    sum += digits[i] * (10 - i);
  }
  var check1 = (sum * 10) % 11;
  if (check1 == 10) check1 = 0;
  if (check1 != digits[9]) return false;

  sum = 0;
  for (var i = 0; i < 10; i++) {
    sum += digits[i] * (11 - i);
  }
  var check2 = (sum * 10) % 11;
  if (check2 == 10) check2 = 0;
  return check2 == digits[10];
}

/// Formata um CPF no padrão `000.000.000-00`.
String formatCpf(String rawCpf) {
  final cpf = cleanCpf(rawCpf);
  if (cpf.length <= 3) return cpf;
  if (cpf.length <= 6) return '${cpf.substring(0, 3)}.${cpf.substring(3)}';
  if (cpf.length <= 9) {
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6)}';
  }
  return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9, 11)}';
}

/// Mascara o CPF em conformidade com a LGPD (`***.123.456-**`).
String maskCpf(String rawCpf) {
  final cpf = cleanCpf(rawCpf);
  if (cpf.length != 11) return '***.***.***-**';
  return '***.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-**';
}

/// Formata telefone brasileiro com DDD (`(XX) XXXXX-XXXX` ou `(XX) XXXX-XXXX`).
String formatPhoneBr(String rawPhone) {
  var digits = rawPhone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('55') && digits.length >= 12) {
    digits = digits.substring(2);
  }
  if (digits.length > 11) digits = digits.substring(0, 11);
  if (digits.length <= 2) return digits;
  if (digits.length <= 6) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2)}';
  }
  if (digits.length <= 10) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
  }
  return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7, 11)}';
}

/// Formatador de entrada em tempo real para campo de CPF.
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatCpf(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formatador de entrada em tempo real para campo de telefone brasileiro.
class PhoneBrInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatPhoneBr(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
