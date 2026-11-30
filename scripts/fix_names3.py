# -*- coding: utf-8 -*-
"""Corrections explicites : regex sans espace, resumeLabel réactif, Cdt {n}, cas particuliers."""

def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70]))
        return
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf:
        txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:60]))

# 1) regex sans espace : "Joueur1" aussi reconnu
edit('lib/domain/models.dart',
     r"r'^(?:joueur|player|spēlētājs)\s+(\d+)$'",
     r"r'^(?:joueur|player|spēlētājs)\s*(\d+)$'")
edit('lib/theme/app_theme.dart',
     r"r'^joueur\s+(\d+)$',",
     r"r'^(?:joueur|player|spēlētājs)\s*(\d+)$',")

# 2) 'Cdt 1' en dur -> clé traduite
edit('lib/domain/game_controller.dart',
     "raw.isEmpty ? (count == 1 ? tt('setup_default_commander') : 'Cdt ${i + 1}') : raw,",
     "raw.isEmpty ? (count == 1 ? tt('setup_default_commander') : tt('d_cdt_n', {'n': '${i + 1}'})) : raw,")

# 3) cas particuliers playerById / winners.first / ArchivedGame
edit('lib/domain/game_controller.dart',
     "{'v0': playerById(playerId).name}",
     "{'v0': displayPlayerName(playerById(playerId).name)}")
edit('lib/domain/models.dart',
     "return tt('victory_solo', {'name': winners.first.name});",
     "return tt('victory_solo', {'name': displayPlayerName(winners.first.name)});")
edit('lib/ui/sheets/table_link_sheet.dart',
     "link.seats.values.map((id) => game.playerById(id).name).join(', ')",
     "link.seats.values.map((id) => displayPlayerName(game.playerById(id).name)).join(', ')")
edit('lib/ui/night/night_hub_screen.dart',
     "'${game.format} · ${game.players.join(', ')}',",
     "'${game.format} · ${game.players.map(displayPlayerName).join(', ')}',")
edit('lib/ui/night/night_hub_screen.dart',
     "title: Text(game.winner ?? context.t('night_no_winner')),",
     "title: Text(game.winner == null ? context.t('night_no_winner') : displayPlayerName(game.winner!)),")

# 4) avatar : playerTag (garde le numéro, pas la lettre J) au lieu de playerInitial
for f in ['lib/ui/sheets/table_link_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    n = txt.count('playerInitial(player.name)')
    txt = txt.replace('playerInitial(player.name)', 'playerTag(player.name)')
    if crlf:
        txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, 'playerTag x', n)

# 5) resumeLabel réactif à la langue (app_state.dart)
edit('lib/app_state.dart',
     '  String? resumeLabel;',
     """  ({int round, List<String> names})? _parked;

  /// Label du bouton « Reprendre », recalculé à chaque lecture :
  /// il suit immédiatement le changement de langue.
  String? get resumeLabel {
    final p = _parked;
    if (p == null) return null;
    return tt('d_resume', {
      'round': '${p.round}',
      'names': p.names.map(displayPlayerName).join(', '),
    });
  }""")
edit('lib/app_state.dart',
     """        final names = preview.game.players
            .map((player) => displayPlayerName(player.name))
            .join(', ');
        resumeLabel = tt('d_resume', {'round': '${preview.game.roundNumber}', 'names': names});""",
     """        _parked = (
          round: preview.game.roundNumber,
          names: [for (final p in preview.game.players) p.name],
        );""")
edit('lib/app_state.dart',
     """      final names = current.game.players
          .map((player) => displayPlayerName(player.name))
          .join(', ');
      resumeLabel = tt('d_resume', {'round': '${current.game.roundNumber}', 'names': names});""",
     """      _parked = (
        round: current.game.roundNumber,
        names: [for (final p in current.game.players) p.name],
      );""")
edit('lib/app_state.dart', 'resumeLabel = null;', '_parked = null;', count=0)
print('done')
