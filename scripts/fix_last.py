# -*- coding: utf-8 -*-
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

edit('lib/ui/night/night_hub_screen.dart',
     'title: Text(\n                  board[i].name,',
     'title: Text(\n                  displayPlayerName(board[i].name),')
edit('lib/ui/sheets/history_sheet.dart',
     'Text(\n                  player.name,',
     'Text(\n                  displayPlayerName(player.name),')
edit('lib/ui/sheets/table_link_sheet.dart',
     'marks = [\n      player.name,',
     'marks = [\n      displayPlayerName(player.name),')
edit('lib/ui/table/table_screen.dart',
     'final name = widget.controller.playerById(crown.gainedId).name;',
     'final name = displayPlayerName(widget.controller.playerById(crown.gainedId).name);')
edit('lib/ui/table/table_screen.dart',
     ': game.playerById(game.archenemyId!).name;',
     ': displayPlayerName(game.playerById(game.archenemyId!).name);')
edit('lib/domain/game_controller.dart',
     "{'v0': found.owner.name, 'v1': found.commander.name,",
     "{'v0': displayPlayerName(found.owner.name), 'v1': displayCommanderName(found.commander.name),")
edit('lib/domain/game_controller.dart',
     "_commit('${found.owner.name} renomme ${found.commander.name}', () {",
     "_commit(tt('d_owner_renomme_cmd', {'owner': displayPlayerName(found.owner.name), 'cmd': displayCommanderName(found.commander.name)}), () {")
edit('lib/domain/game_controller.dart',
     "_commit('${found.owner.name} retire ${found.commander.name}', () {",
     "_commit(tt('d_owner_retire_cmd', {'owner': displayPlayerName(found.owner.name), 'cmd': displayCommanderName(found.commander.name)}), () {")

for f in ['lib/ui/sheets/history_sheet.dart', 'lib/ui/sheets/table_link_sheet.dart',
          'lib/ui/table/table_screen.dart', 'lib/ui/night/night_hub_screen.dart',
          'lib/domain/game_controller.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'domain/models.dart' not in raw and ('displayPlayerName' in raw or 'displayCommanderName' in raw):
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
