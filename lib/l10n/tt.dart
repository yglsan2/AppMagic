import 'package:flutter/foundation.dart';

import 'package:mtg_table/l10n/app_lang.dart';

import 'package:mtg_table/l10n/catalogs.dart';

/// Notifie tout changement de langue pour reconstruire l'arbre (les `tt()`
/// sont lus dans les build, donc un rebuild global suffit).
final langNotifier = ValueNotifier<AppLang>(AppLang.fr);

/// Langue courante, mise à jour par [L10nProvider] / AppController. Permet de
/// traduire hors d'un BuildContext (champs, fonctions statiques, etc.).
AppLang get ttLang => langNotifier.value;
set ttLang(AppLang value) {
  if (langNotifier.value == value) return;
  langNotifier.value = value;
}

/// Problème rencontré pendant une traduction.
enum L10nIssue {
  /// La clé n'existe dans aucune langue : le repli affiche la clé elle-même.
  missingKey,

  /// La valeur existe mais est vide.
  emptyValue,

  /// Un placeholder `{...}` n'a pas été fourni par l'appelant : il est
  /// remplacé par une chaîne vide pour ne rien afficher de brut.
  unresolvedPlaceholder,
}

/// Callback global appelé quand une traduction pose problème (jamais bloquant :
/// `tt()` ne lève jamais d'exception). Par défaut : aucun (mode silencieux).
/// Brancher par ex. sur AppLog pour tracer les traductions manquantes.
void Function(L10nIssue issue, String key, String detail)? onL10nIssue;

void _notify(L10nIssue issue, String key, String detail) {
  final handler = onL10nIssue;
  if (handler == null) return;
  try {
    handler(issue, key, detail);
  } catch (_) {
    // un callback de diagnostic ne doit jamais faire planter l'app
  }
}

final RegExp _placeholderPattern = RegExp(r'\{[a-zA-Z0-9_]+\}');

/// Traduit [key] dans la langue courante. Repli : français, puis la clé.
///
/// Sécurité : ne lève jamais. Si [vars] est fourni, tout placeholder `{...}`
/// restant après substitution est remplacé par '' (et signalé via
/// [onL10nIssue]) pour qu'aucun `{v0}` ne s'affiche jamais à l'écran.
/// Si [vars] est null, le texte est renvoyé tel quel (utile pour les
/// templates affichés puis remplis après coup par `replaceAll`).
String tt(String key, [Map<String, Object?>? vars]) {
  try {
    final lang = ttLang.code;
    var text = catalogFor(lang)[key] ?? catalogFor('fr')[key] ?? key;
    if (catalogFor(lang)[key] == null && catalogFor('fr')[key] == null) {
      _notify(L10nIssue.missingKey, key, 'langue=$lang');
    } else if (text.trim().isEmpty) {
      _notify(L10nIssue.emptyValue, key, 'langue=$lang');
    }
    if (vars != null) {
      for (final entry in vars.entries) {
        text = text.replaceAll('{${entry.key}}', entry.value.toString());
      }
      text = text.replaceAllMapped(_placeholderPattern, (m) {
        _notify(L10nIssue.unresolvedPlaceholder, key,
            'placeholder ${m.group(0)} non fourni (langue=$lang)');
        return '';
      });
    }
    return text;
  } catch (e) {
    _notify(L10nIssue.missingKey, key, 'exception: $e');
    return key;
  }
}
