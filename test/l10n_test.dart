import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_table/l10n/app_lang.dart';
import 'package:mtg_table/l10n/catalogs.dart';
import 'package:mtg_table/l10n/tt.dart';

void main() {
  test('chaque catalogue a les memes cles, non vides', () {
    final fr = catalogFor('fr').keys.toSet();
    for (final code in ['en', 'lv']) {
      final other = catalogFor(code).keys.toSet();
      expect(other, fr, reason: 'catalogue $code diverge de fr');
      for (final entry in catalogFor(code).entries) {
        expect(entry.value.trim().isNotEmpty, true,
            reason: '$code ${entry.key} est vide');
      }
    }
  });

  test('les traductions statiques (sans placeholder) sont remplies', () {
    final fr = catalogFor('fr');
    for (final code in ['fr', 'en', 'lv']) {
      for (final entry in catalogFor(code).entries) {
        // les cles avec {v0} sont des templates avec vars : testees ailleurs
        if (fr[entry.key]?.contains('{') ?? false) continue;
        expect(RegExp(r'\{[a-zA-Z0-9_]+\}').hasMatch(entry.value), false,
            reason: '$code ${entry.key} contient un placeholder brut: ${entry.value}');
      }
    }
  });

  test('tt() ne retourne jamais la cle elle-meme (repli) quelle que soit la langue', () {
    for (final lang in AppLang.values) {
      ttLang = lang;
      for (final key in catalogFor(lang.code).keys) {
        expect(tt(key), isNot(key),
            reason: 'langue ${lang.code}: la cle $key retombe sur elle-meme');
      }
      // avec vars: aucun {vN} ne doit rester
      for (final entry in catalogFor(lang.code).entries) {
        final vars = <String, Object?>{};
        for (final m in RegExp(r'\{([a-zA-Z0-9_]+)\}').allMatches(entry.value)) {
          vars[m.group(1)!] = 'X';
        }
        if (vars.isEmpty) continue;
        final out = tt(entry.key, vars);
        expect(RegExp(r'\{[a-zA-Z0-9_]+\}').hasMatch(out), false,
            reason: 'langue ${lang.code} cle ${entry.key}: placeholder restant dans $out');
      }
    }
    ttLang = AppLang.fr;
  });

  test('le letton ne contient pas de cyrillique', () {
    final cyr = RegExp(r'[\u0400-\u04FF]');
    for (final entry in catalogFor('lv').entries) {
      expect(cyr.hasMatch(entry.value), false,
          reason: 'lv ${entry.key} contient du cyrillique: ${entry.value}');
    }
  });
}
