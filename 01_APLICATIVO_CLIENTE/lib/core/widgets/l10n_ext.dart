import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// Atalho conciso para acessar strings localizadas sem strings hardcoded na UI.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
