import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_table/l10n/app_lang.dart';
import 'package:mtg_table/l10n/catalogs.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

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

  test('tt() ne leve jamais et signale les problèmes via onL10nIssue', () {
    final issues = <L10nIssue>[];
    onL10nIssue = (issue, key, detail) => issues.add(issue);
    try {
      // clé inconnue -> repli sur la clé + notification, pas d'exception
      expect(tt('cle_inexistante_xyz'), 'cle_inexistante_xyz');
      expect(issues, contains(L10nIssue.missingKey));

      // placeholder non fourni -> vidé, notifié, jamais de {v0} affiché
      final k = catalogFor('fr').keys.firstWhere((k) =>
          RegExp(r'\{v0\}').hasMatch(catalogFor('fr')[k]!) &&
          !RegExp(r'\{v1\}').hasMatch(catalogFor('fr')[k]!));
      final out = tt(k, {});
      expect(out.contains('{v0}'), false,
          reason: 'placeholder {v0} encore présent dans: $out');
      expect(issues, contains(L10nIssue.unresolvedPlaceholder));

      // vars null -> texte tel quel (templates affichés volontairement)
      final tpl = tt(k);
      expect(tpl.contains('{v0}'), true);

      // un handler qui throw ne doit pas faire planter tt()
      onL10nIssue = (issue, key, detail) => throw StateError('boom');
      expect(tt('cle_inexistante_xyz'), 'cle_inexistante_xyz');
    } finally {
      onL10nIssue = null;
      ttLang = AppLang.fr;
    }
  });
  test('displayPlayerName re-traduit les noms par défaut (avec ou sans espace)', () {
    ttLang = AppLang.fr;
    expect(displayPlayerName('Joueur 2'), 'Joueur 2');
    expect(displayPlayerName('Joueur2'), 'Joueur 2');
    ttLang = AppLang.en;
    expect(displayPlayerName('Joueur 2'), 'Player 2');
    expect(displayPlayerName('Joueur2'), 'Player 2');
    expect(displayPlayerName('Player 3'), 'Player 3');
    ttLang = AppLang.lv;
    expect(displayPlayerName('Joueur 4'), 'Spēlētājs 4');
    expect(displayPlayerName('Spēlētājs4'), 'Spēlētājs 4');
    // un nom personnalisé n'est jamais touché
    expect(displayPlayerName('Alice'), 'Alice');
    ttLang = AppLang.fr;
  });

  test('translateEmbeddedNames re-traduit les noms embarqués dans un texte', () {
    ttLang = AppLang.en;
    expect(translateEmbeddedNames('Joueur 2 est à terre'), 'Player 2 est à terre');
    expect(translateEmbeddedNames('Joueur1 + Player 3 reviennent'), 'Player 1 + Player 3 reviennent');
    ttLang = AppLang.lv;
    expect(translateEmbeddedNames('Joueur 4 sāk'), 'Spēlētājs 4 sāk');
    // texte sans nom par défaut : inchangé
    expect(translateEmbeddedNames('Alice gagne 5 PV'), 'Alice gagne 5 PV');
    ttLang = AppLang.fr;
  });

  test('marqueur neutre : nom par défaut stocké neutre, affiché dans la langue courante', () {
    expect(normalizePlayerName('Joueur 2'), '@joueur:2');
    expect(normalizePlayerName('Joueur2'), '@joueur:2');
    expect(normalizePlayerName('Player 3'), '@joueur:3');
    expect(normalizePlayerName('Spēlētājs4'), '@joueur:4');
    expect(normalizePlayerName('@joueur:5'), '@joueur:5');
    ttLang = AppLang.en;
    expect(displayPlayerName('@joueur:2'), 'Player 2');
    expect(translateEmbeddedNames('tour de @joueur:3'), 'tour de Player 3');
    ttLang = AppLang.lv;
    expect(displayPlayerName('@joueur:2'), 'Spēlētājs 2');
    ttLang = AppLang.fr;
    expect(displayPlayerName('@joueur:2'), 'Joueur 2');
  });

  test('pseudo personnalisé toujours conservé tel quel (jamais traduit)', () {
    expect(normalizePlayerName('Kévin'), 'Kévin');
    ttLang = AppLang.en;
    expect(displayPlayerName('Kévin'), 'Kévin');
    ttLang = AppLang.lv;
    expect(displayPlayerName('Kévin'), 'Kévin');
    ttLang = AppLang.fr;
  });

  test('commandant : marqueur neutre, affichage traduit, pseudo conservé', () {
    expect(normalizeCommanderName('Commandant'), '@cmd:');
    expect(normalizeCommanderName('Cdt 2'), '@cmd:2');
    expect(normalizeCommanderName('Atraxa'), 'Atraxa');
    ttLang = AppLang.en;
    expect(displayCommanderName('@cmd:'), 'Commander');
    expect(displayCommanderName('@cmd:2'), 'Cdr 2');
    ttLang = AppLang.lv;
    expect(displayCommanderName('@cmd:'), 'Komandieris');
    expect(displayCommanderName('@cmd:2'), 'Kmd 2');
    expect(displayCommanderName('Atraxa'), 'Atraxa');
    ttLang = AppLang.fr;
  });

  test('Game.start : noms par défaut en marqueurs, pseudos conservés, legacy normalisé au chargement', () {
    final game = Game.start(
      format: MatchFormat.duel,
      playerCount: 2,
      names: ['', 'Bob'],
    );
    expect(game.players[0].name, '@joueur:1');
    expect(game.players[0].displayName, 'Joueur 1');
    expect(game.players[1].name, 'Bob');
    expect(game.players[1].displayName, 'Bob');
    // aller-retour JSON : toujours le marqueur
    final restored = Game.fromJson(game.toJson());
    expect(restored.players[0].name, '@joueur:1');
    // sauvegarde ancienne avec nom localisé : normalisée au chargement
    final legacyJson = game.toJson();
    legacyJson['players'][0]['name'] = 'Player 1';
    final legacy = Game.fromJson(legacyJson);
    expect(legacy.players[0].name, '@joueur:1');
    expect(legacy.players[0].displayName, 'Joueur 1');
    ttLang = AppLang.en;
    expect(legacy.players[0].displayName, 'Player 1');
    ttLang = AppLang.fr;
  });

}
