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

# pastilles : numéro (playerTag) au lieu de « J »
edit('lib/ui/sheets/players_sheet.dart', 'playerInitial(player.name),', 'playerTag(player.name),')
edit('lib/ui/sheets/restart_sheet.dart', 'playerInitial(players[i].name),', 'playerTag(players[i].name),')
edit('lib/ui/widgets/player_panel.dart', 'playerInitial(owner.name),', 'playerTag(owner.name),', count=0)

# couronne / initiative : nom traduit dans le label
edit('lib/domain/game_controller.dart',
     'final name = playerById(attackerId).name;',
     'final name = displayPlayerName(playerById(attackerId).name);')
print('done')
