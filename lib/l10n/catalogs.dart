import 'package:mtg_table/l10n/catalog_en.dart';
import 'package:mtg_table/l10n/catalog_fr.dart';
import 'package:mtg_table/l10n/catalog_lv.dart';

/// Registre des catalogues par code de langue.
///
/// **Pour ajouter une langue** : créer `catalog_xx.dart`
/// (`const Map<String, String> catalogXx = {...}`) et l'ajouter ici.
const Map<String, Map<String, String>> kCatalogs = {
  'fr': catalogFr,
  'en': catalogEn,
  'lv': catalogLv,
};

/// Catalogue de [code], repli : français, puis map vide (la clé elle-même
/// sert alors de texte, ce qui reste lisible pour une clé anglais).
Map<String, String> catalogFor(String code) =>
    kCatalogs[code] ?? kCatalogs['fr'] ?? const {};
