import 'package:flutter/foundation.dart';
import 'package:mtg_table/l10n/app_lang.dart';
import 'package:mtg_table/l10n/catalog_en.dart';
import 'package:mtg_table/l10n/catalog_fr.dart';
import 'package:mtg_table/l10n/catalog_lv.dart';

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
  var text = switch (ttLang) {
    AppLang.fr => catalogFr[key] ?? key,
    AppLang.en => catalogEn[key] ?? catalogFr[key] ?? key,
    AppLang.lv => catalogLv[key] ?? catalogFr[key] ?? key,
  };
  if (vars != null) {
    for (final entry in vars.entries) {
      text = text.replaceAll('{${entry.key}}', entry.value.toString());
    }
  }
  return text;
}
