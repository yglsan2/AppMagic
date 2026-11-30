# -*- coding: utf-8 -*-
"""Bénédiction : vrai toggle on/off + marqueurs optionnels toujours visibles (gris) + textes d'aide."""
import re

def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70])); return
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:55]))

def set_value(catalog, key, value):
    raw = open(catalog, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    pat = re.compile(r"('" + re.escape(key) + r"': ')(?:[^'\\]|\\.)*(')")
    assert pat.search(txt), key
    txt = pat.sub(lambda m: m.group(1) + value.replace('\\', '\\\\').replace("'", "\\'") + m.group(2), txt, count=1)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(catalog, 'w', encoding='utf-8', newline='').write(txt)
    print('ok value', catalog, key)

# 1) toggleBlessing : vrai interrupteur
edit('lib/domain/game_controller.dart',
     """  void toggleBlessing(String playerId) {
    final player = playerById(playerId);
    // La bénédiction ne se retire pas une fois acquise (CR 702.153).
    if (player.blessing) return;
    _commitSeat(playerId, tt('d2_player_name_a_la_benediction_b6d68a', {'v0': displayPlayerName(player.name)}), () => player.blessing = true);
  }""",
     """  void toggleBlessing(String playerId) {
    final player = playerById(playerId);
    final on = !player.blessing;
    _commitSeat(
      playerId,
      on
          ? tt('d2_player_name_a_la_benediction_b6d68a', {'v0': displayPlayerName(player.name)})
          : tt('d2_player_name_retire_la_benediction', {'v0': displayPlayerName(player.name)}),
      () => player.blessing = on,
    );
  }""")

# 2) roue crantée : interrupteur toujours actif
edit('lib/ui/sheets/counters_sheet.dart',
     '              onChanged: player.blessing\n                  ? null\n                  : (_) => controller.toggleBlessing(playerId),',
     '              onChanged: (_) => controller.toggleBlessing(playerId),')

# 3) panneau joueur : marqueurs optionnels toujours visibles (gris quand éteints)
edit('lib/ui/widgets/player_panel.dart',
     '      if (full || game.monarchId == player.id)\n        toggle(\n          tip: tipMonarch,',
     '      toggle(\n          tip: tipMonarch,')
edit('lib/ui/widgets/player_panel.dart',
     '      if (full || game.initiativeId == player.id)\n        toggle(\n          tip: tipInitiative,',
     '      toggle(\n          tip: tipInitiative,')
edit('lib/ui/widgets/player_panel.dart',
     '      if (player.blessing)\n        toggle(\n          tip: tipBlessing,',
     '      toggle(\n          tip: tipBlessing,')

# 4) test : la bénédiction se retire maintenant
edit('test/game_test.dart',
     """  test('la bénédiction ne se retire pas', () {
    final game = pod();
    final id = game.game.players[0].id;
    game.toggleBlessing(id);
    expect(game.playerById(id).blessing, isTrue);
    game.toggleBlessing(id);
    expect(game.playerById(id).blessing, isTrue);
    game.undo();
    expect(game.playerById(id).blessing, isFalse);
  });""",
     """  test('la bénédiction se met et se retire (toggle)', () {
    final game = pod();
    final id = game.game.players[0].id;
    game.toggleBlessing(id);
    expect(game.playerById(id).blessing, isTrue);
    game.toggleBlessing(id);
    expect(game.playerById(id).blessing, isFalse);
    game.toggleBlessing(id);
    expect(game.playerById(id).blessing, isTrue);
    game.undo();
    expect(game.playerById(id).blessing, isFalse);
  });""")

# 5) textes d'aide : la bénédiction se toggle
set_value('lib/l10n/catalog_fr.dart', 's_une_fois_obtenue_elle_reste_pour_la_partie_b09cf2',
          'Allumable et éteignable à tout moment (roue crantée ou panneau du joueur).')
set_value('lib/l10n/catalog_en.dart', 's_une_fois_obtenue_elle_reste_pour_la_partie_b09cf2',
          'Can be turned on and off at any time (gear or player panel).')
set_value('lib/l10n/catalog_lv.dart', 's_une_fois_obtenue_elle_reste_pour_la_partie_b09cf2',
          'Var ieslēgt un izslēgt jebkurā laikā (zobrats vai spēlētāja panelis).')
set_value('lib/l10n/catalog_fr.dart', 's_la_cite_avec_la_fleche_qui_monte_c_est_la_be_2cf422',
          'La cité avec la flèche qui monte, c’est la bénédiction. On l’obtient par l’Ascension : dix permanents. Vous pouvez l’allumer et l’éteindre depuis la roue crantée ou le panneau du joueur.')
set_value('lib/l10n/catalog_en.dart', 's_la_cite_avec_la_fleche_qui_monte_c_est_la_be_2cf422',
          'The city with the rising arrow is the City’s Blessing. You get it through Ascension: ten permanents. You can turn it on and off from the gear or the player panel.')
set_value('lib/l10n/catalog_lv.dart', 's_la_cite_avec_la_fleche_qui_monte_c_est_la_be_2cf422',
          'Pilsēta ar augšup vērsto bultiņu ir Pilsētas svētība. To iegūst ar Ascension: desmit pastāvīgie. To var ieslēgt un izslēgt no zobrata vai spēlētāja paneļa.')
print('done')
