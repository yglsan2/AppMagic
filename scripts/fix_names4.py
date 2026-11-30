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

edit('lib/ui/sheets/dice_sheet.dart',
     "rolls.add('${players[i].name} $value');",
     "rolls.add('${displayPlayerName(players[i].name)} $value');")
edit('lib/ui/sheets/restart_sheet.dart',
     'title: Text(players[i].name),',
     'title: Text(displayPlayerName(players[i].name)),')
edit('lib/ui/widgets/player_panel.dart',
     'label: player.name,',
     'label: displayPlayerName(player.name),')
edit('lib/ui/widgets/player_panel.dart',
     'title: player.name,',
     'title: displayPlayerName(player.name),')
edit('lib/domain/game_controller.dart',
     "{'v0': playerById(now).name}",
     "{'v0': displayPlayerName(playerById(now).name)}")
edit('lib/domain/game_controller.dart',
     "flash('${defender.name} hors jeu · ${plan.source}');",
     "flash('${displayPlayerName(defender.name)} hors jeu · ${plan.source}');")
edit('lib/domain/game_controller.dart',
     "{'v0': defender.name}",
     "{'v0': displayPlayerName(defender.name)}")
edit('lib/domain/game_controller.dart',
     "{'v0': plans.first.defender.name,",
     "{'v0': displayPlayerName(plans.first.defender.name),")
edit('lib/domain/game_controller.dart',
     'if (!game.sharedLife) return player.name;',
     'if (!game.sharedLife) return displayPlayerName(player.name);')
edit('lib/domain/game_controller.dart',
     'if (i ~/ 2 == team) game.players[i].name,',
     'if (i ~/ 2 == team) displayPlayerName(game.players[i].name),')
edit('lib/domain/game_controller.dart',
     'final gained = playerById(now).name;',
     'final gained = displayPlayerName(playerById(now).name);')
edit('lib/domain/game_controller.dart',
     'lost = game.players[index].name;',
     'lost = displayPlayerName(game.players[index].name);')
print('done')
