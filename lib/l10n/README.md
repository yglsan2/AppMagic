# Ajouter une langue à LifeStack

LifeStack a une base l10n standard : **un seul endroit à éditer par étape**, et
le reste est automatique (repli français si une clé manque).

## Étapes

1. **`lib/l10n/app_lang.dart`** : ajouter un membre à l'enum `AppLang`
   (ex: `de,`), avec son `nativeName` (ex: `'Deutsch'`).

2. **`lib/l10n/languages.dart`** : ajouter `LangDef(AppLang.de, 'Deutsch')`
   à `kLanguages`. La langue apparaît alors dans le sélecteur (drapeau).

3. **`lib/l10n/catalog_xx.dart`** : créer le catalogue
   `const Map<String, String> catalogXx = { 'clé': 'traduction', ... }`,
   puis l'enregistrer dans **`lib/l10n/catalogs.dart`** (`'de': catalogDe`).
   Astuce : copier `catalog_fr.dart` comme base, traduire, et laisser les
   clés manquantes en français (le repli FR s'applique automatiquement).

4. **Drapeau** (optionnel) : dans `lib/ui/widgets/lang_flag.dart`, ajouter un
   `case AppLang.de: _de(canvas, size);` et le mettre dans `_hasFlag`.
   Sans ça, un drapeau générique (code sur fond sombre) est dessiné.

5. **Formats** : rien à faire — `format_l10n.dart` dérive les clés
   `format_<nom>_label/detail/help` du nom de l'enum `MatchFormat`.

## Ce qui est automatique

- `tt('clé')` / `context.t('clé')` lisent le catalogue de la langue courante
  (`catalogFor(code)`), repli FR, puis la clé elle-même.
- Le changement de langue reconstruit tout l'arbre (`langNotifier`).
- `scripts/build_l10n.py` (ne pas lancer aveuglément : il régénère les
  catalogues depuis ses `add(...)` — y ajouter les nouvelles clés si besoin).

## Tester

`flutter analyze --no-pub` puis `flutter test --no-pub`, et visuellement :
drapeau → nouvelle langue.
