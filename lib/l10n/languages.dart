import 'package:flutter/material.dart';
import 'package:mtg_table/l10n/app_lang.dart';

/// Définition d'une langue supportée.
///
/// **Pour ajouter une langue**, suivre `lib/l10n/README.md` :
/// 1. ajouter un membre à `AppLang` (app_lang.dart) ;
/// 2. ajouter une entrée ici ;
/// 3. ajouter `catalog_xx.dart` + l'enregistrer dans `catalogs.dart` ;
/// 4. (optionnel) dessiner le drapeau dans `lang_flag.dart`, sinon le
///    drapeau générique (2 lettres) est utilisé automatiquement.
class LangDef {
  const LangDef(this.lang, this.nativeName);

  final AppLang lang;
  final String nativeName;

  String get code => lang.code;
  Locale get locale => lang.locale;
}

/// Liste centrale des langues proposées dans l'UI.
const List<LangDef> kLanguages = [
  LangDef(AppLang.fr, 'Français'),
  LangDef(AppLang.en, 'English'),
  LangDef(AppLang.lv, 'Latviešu'),
];
