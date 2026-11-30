# -*- coding: utf-8 -*-
"""displayPlayerName: re-traduit les noms par défaut à l'affichage."""

def edit(f, old, new):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, old[:60].replace('\n', '\\n'))
        return
    txt = txt.replace(old, new)
    if crlf:
        txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, old[:55].replace('\n', '\\n'))

HELPER = (
    "String playerNameKey(String name) => name.trim().toLowerCase();\n"
    "\n"
    "/// Nom affiché : re-traduit à la volée les noms par défaut stockés dans une\n"
    "/// partie (\"Joueur 3\", \"Player 3\", \"Spēlētājs 3\") dans la langue courante.\n"
    "String displayPlayerName(String name) {\n"
    "  final m = RegExp(r'^(?:joueur|player|spēlētājs)\\s+(\\d+)$', caseSensitive: false)\n"
    "      .firstMatch(name.trim());\n"
    "  if (m == null) return name;\n"
    "  return tt('d_player_n', {'n': m.group(1)!});\n"
    "}\n"
)

edit('lib/domain/models.dart',
     'String playerNameKey(String name) => name.trim().toLowerCase();',
     HELPER)

edit('lib/domain/models.dart',
     'String seatTitle(Game game, Player player) {\n'
     '  if (!game.sharedLife) return player.name;\n'
     '  final index = game.indexOf(player.id);\n'
     '  if (index < 0) return player.name;\n'
     "  return tt('d2_eq_index_2_1_player_name_61321a', {'v0': index ~/ 2 + 1, 'v1': player.name});\n"
     '}',
     'String seatTitle(Game game, Player player) {\n'
     '  if (!game.sharedLife) return displayPlayerName(player.name);\n'
     '  final index = game.indexOf(player.id);\n'
     '  if (index < 0) return displayPlayerName(player.name);\n'
     "  return tt('d2_eq_index_2_1_player_name_61321a', {'v0': index ~/ 2 + 1, 'v1': displayPlayerName(player.name)});\n"
     '}')

edit('lib/ui/setup/first_player_draw.dart',
     "tt('d_starts', {'name': winner!.name})",
     "tt('d_starts', {'name': displayPlayerName(winner!.name)})")
edit('lib/ui/setup/first_player_draw.dart',
     '? spotlight.name',
     '? displayPlayerName(spotlight.name)')
edit('lib/ui/setup/first_player_draw.dart',
     "context.t('draw_go', {'name': winner!.name})",
     "context.t('draw_go', {'name': displayPlayerName(winner!.name)})")
edit('lib/ui/setup/first_player_draw.dart',
     '                        player.name,',
     '                        displayPlayerName(player.name),')

edit('lib/ui/table/table_screen.dart',
     '                      child: Text(player.name),',
     '                      child: Text(displayPlayerName(player.name)),')
edit('lib/ui/table/table_screen.dart',
     "_toastPane('${player.name} : ${scorePaneLabel(pane)}');",
     "_toastPane('${displayPlayerName(player.name)} : ${scorePaneLabel(pane)}');")
edit('lib/ui/table/table_screen.dart',
     "'${player.name} ${_formatClock",
     "'${displayPlayerName(player.name)} ${_formatClock")

edit('lib/app_state.dart',
     '            .map((player) => player.name)',
     '            .map((player) => displayPlayerName(player.name))')

# imports models.dart si besoin
import re
for f in ['lib/app_state.dart', 'lib/ui/setup/first_player_draw.dart', 'lib/ui/table/table_screen.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'displayPlayerName' in raw and 'domain/models.dart' not in raw:
        crlf = '\r\n' in raw
        txt = raw.replace('\r\n', '\n')
        lines = txt.split('\n')
        idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
        lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/domain/models.dart';")
        txt = '\n'.join(lines)
        if crlf:
            txt = txt.replace('\n', '\r\n')
        open(f, 'w', encoding='utf-8', newline='').write(txt)
        print('+import models', f)
print('done')
