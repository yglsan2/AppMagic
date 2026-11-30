# -*- coding: utf-8 -*-
f = 'test/l10n_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
tests = """
  test('marqueur neutre : nom par défaut stocké neutre, affiché dans la langue courante', () {
    expect(normalizePlayerName('Joueur 2'), '@joueur:2');
    expect(normalizePlayerName('Joueur2'), '@joueur:2');
    expect(normalizePlayerName('Player 3'), '@joueur:3');
    expect(normalizePlayerName('Spēlētājs4'), '@joueur:4');
    expect(normalizePlayerName('@joueur:5'), '@joueur:5');
    ttLang = AppLang.en;
    expect(displayPlayerName('@joueur:2'), 'Player 2');
    expect(translateEmbeddedNames('tour de @joueur:3'), 'turn of Player 3');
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
"""
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + tests + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
