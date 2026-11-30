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

/// Traduit [key] dans la langue courante. Repli : français, puis la clé.
String tt(String key, [Map<String, Object?>? vars]) {
  final lang = ttLang.code;
  var text = catalogFor(lang)[key] ?? catalogFor('fr')[key] ?? key;
  if (vars != null) {
    for (final entry in vars.entries) {
      text = text.replaceAll('{${entry.key}}', entry.value.toString());
    }
  }
  return text;
}
