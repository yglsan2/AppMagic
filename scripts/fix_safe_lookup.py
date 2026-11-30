# -*- coding: utf-8 -*-
"""playerByIdOrNull + appels réseau/UI sûrs (pas de StateError sur id périmé)."""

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

# models.dart : lookup tolérant
edit('lib/domain/models.dart',
     """  Player playerById(String id) {
    return players.firstWhere((player) => player.id == id);
  }""",
     """  Player playerById(String id) {
    return players.firstWhere((player) => player.id == id);
  }

  /// Lookup tolérant : null si le joueur n'est plus à la table (id réseau périmé).
  Player? playerByIdOrNull(String id) {
    for (final player in players) {
      if (player.id == id) return player;
    }
    return null;
  }""")

# game_controller : délégué tolérant
edit('lib/domain/game_controller.dart',
     '  Player playerById(String id) => game.playerById(id);',
     """  Player playerById(String id) => game.playerById(id);

  /// Lookup tolérant (réseau / sièges) : null au lieu d'une StateError.
  Player? playerByIdOrNull(String id) => game.playerByIdOrNull(id);""")

# table_screen : combat ask (joueur peut avoir abandonné entre-temps)
edit('lib/ui/table/table_screen.dart',
     """    final monarch = controller.playerById(ask.monarchId);
    final attacker = ask.attackerId == null
        ? null
        : controller.playerById(ask.attackerId!);""",
     """    final monarch = controller.playerByIdOrNull(ask.monarchId);
    if (monarch == null) return const SizedBox.shrink();
    final attacker = ask.attackerId == null
        ? null
        : controller.playerByIdOrNull(ask.attackerId!);""")

# table_screen : archenemy
edit('lib/ui/table/table_screen.dart',
     """    final villain = game.archenemyId == null
        ? tt('s_archennemi_0b6491')
        : displayPlayerName(game.playerById(game.archenemyId!).name);""",
     """    final villain = game.archenemyId == null
        ? tt('s_archennemi_0b6491')
        : game.playerByIdOrNull(game.archenemyId!) == null
            ? tt('s_archennemi_0b6491')
            : displayPlayerName(game.playerByIdOrNull(game.archenemyId!)!.name);""")

# table_link_sheet : sièges réseau
edit('lib/ui/sheets/table_link_sheet.dart',
     "tt('d_seats_taken', {'names': link.seats.values.map((id) => displayPlayerName(game.playerById(id).name)).join(', ')}),",
     "tt('d_seats_taken', {'names': link.seats.values.map((id) => game.playerByIdOrNull(id)).whereType<Player>().map((p) => displayPlayerName(p.name)).join(', ')}),")
print('done')
