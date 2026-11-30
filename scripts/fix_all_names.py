# -*- coding: utf-8 -*-
"""Balayage final : translateEmbeddedNames + tous les affichages de noms restants + recap traduit."""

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

# A) helper dans models.dart
edit('lib/domain/models.dart',
     """String displayPlayerName(String name) {
  final m = RegExp(r'^(?:joueur|player|spēlētājs)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(name.trim());
  if (m == null) return name;
  return tt('d_player_n', {'n': m.group(1)!});
}""",
     """String displayPlayerName(String name) {
  final m = RegExp(r'^(?:joueur|player|spēlētājs)\\s*(\\d+)$', caseSensitive: false)
      .firstMatch(name.trim());
  if (m == null) return name;
  return tt('d_player_n', {'n': m.group(1)!});
}

final RegExp _embeddedNamePattern = RegExp(
  r'\\b(?:joueur|player|spēlētājs)\\s*(\\d+)\\b',
  caseSensitive: false,
);

/// Re-traduit dans un texte composé les noms par défaut embarqués
/// (« Joueur 2 » -> « Player 2 ») : journaux, flashs, logs enregistrés.
String translateEmbeddedNames(String text) {
  return text.replaceAllMapped(_embeddedNamePattern, (m) {
    return tt('d_player_n', {'n': m.group(1)!});
  });
}""")

# B) history / life log / stats / fiches
edit('lib/ui/sheets/history_sheet.dart',
     'title: Text(event.label),',
     'title: Text(translateEmbeddedNames(event.label)),')
edit('lib/ui/sheets/life_log_sheet.dart',
     "initial: owner == null ? '?' : playerInitial(owner.name),",
     "initial: owner == null ? '?' : playerTag(owner.name),", count=0)
edit('lib/ui/sheets/life_log_sheet.dart',
     'title: entry.summary,',
     'title: translateEmbeddedNames(entry.summary),', count=0)
edit('lib/ui/sheets/life_log_sheet.dart',
     "'reason': entry.reason == null ? '' : ' · ${entry.reason}'",
     "'reason': entry.reason == null ? '' : ' · ${translateEmbeddedNames(entry.reason!)}'", count=0)
edit('lib/ui/night/night_stats_sheet.dart',
     'title: Text(\n                        board[i].name,',
     'title: Text(\n                        displayPlayerName(board[i].name),')

# C) fiche joueur (engrenage) et panneau joueur
edit('lib/ui/sheets/player_sheet.dart',
     'child: Text(\n                      player.name,',
     'child: Text(\n                      displayPlayerName(player.name),')
edit('lib/ui/sheets/player_sheet.dart',
     'playerInitial(player.name),',
     'playerTag(player.name),')
edit('lib/ui/sheets/player_sheet.dart',
     'initial: player.name,',
     'initial: displayPlayerName(player.name),')
edit('lib/ui/widgets/player_panel.dart',
     'name: player.name,',
     'name: displayPlayerName(player.name),')
edit('lib/ui/widgets/player_panel.dart',
     'playerName: player.name,',
     'playerName: displayPlayerName(player.name),')
edit('lib/ui/widgets/player_panel.dart',
     'playerInitial(player.name),',
     'playerTag(player.name),', count=0)
edit('lib/ui/widgets/player_panel.dart',
     'Text(\n                player.name,',
     'Text(\n                displayPlayerName(player.name),')

# D) toast des flashs
edit('lib/ui/table/table_screen.dart',
     '_showToast(widget.controller.flashText, const Duration(seconds: 2));',
     '_showToast(translateEmbeddedNames(widget.controller.flashText), const Duration(seconds: 2));')

# E) recap : noms + libellés en dur -> clés traduites
edit('lib/domain/recap.dart',
     "buf.writeln('Fin · ${names.isEmpty ? '—' : names}');",
     "buf.writeln(tt('s_recap_fin', {'names': names.isEmpty ? '—' : names}));")
edit('lib/domain/recap.dart',
     "' · ${_formatDuration(Duration(milliseconds: player.timeSpentMs))} de tour';",
     "tt('d_recap_de_tour', {'v0': _formatDuration(Duration(milliseconds: player.timeSpentMs))});")
edit('lib/domain/recap.dart',
     "buf.writeln('Plan · ${game.currentPlane}');",
     "buf.writeln(tt('d_recap_plan', {'v0': game.currentPlane}));")
edit('lib/domain/recap.dart',
     "buf.writeln('Derniers coups :');",
     "buf.writeln(tt('d_recap_derniers_coups'));")
edit('lib/domain/recap.dart',
     "tt('d_recap_players', {'v0': game.players.join(', ')}));",
     "tt('d_recap_players', {'v0': game.players.map(displayPlayerName).join(', ')}));")
edit('lib/domain/recap.dart',
     "tt('d2_vainqueur_game_winner_8b286f', {'v0': game.winner}));",
     "tt('d2_vainqueur_game_winner_8b286f', {'v0': displayPlayerName(game.winner!)}));")
edit('lib/domain/recap.dart',
     "buf.writeln('Commandants · ${game.commanders.join(' · ')}');",
     "buf.writeln(tt('d_recap_commandants', {'v0': game.commanders.join(' · ')}));")

# F) imports models.dart manquants
for f in ['lib/ui/sheets/history_sheet.dart', 'lib/ui/night/night_stats_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if ('displayPlayerName' in raw or 'translateEmbeddedNames' in raw) and 'domain/models.dart' not in raw:
        crlf = '\r\n' in raw
        txt = raw.replace('\r\n', '\n')
        lines = txt.split('\n')
        idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
        lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/domain/models.dart';")
        txt = '\n'.join(lines)
        if crlf: txt = txt.replace('\n', '\r\n')
        open(f, 'w', encoding='utf-8', newline='').write(txt)
        print('+import models:', f)
print('done')
