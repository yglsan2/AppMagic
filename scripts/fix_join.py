# -*- coding: utf-8 -*-
f = 'lib/ui/stats/stats_screen.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = "'${game.players.join(' · ')}" + chr(92) + "n'"
new = "'${translateEmbeddedNames(game.players.join(' · '))}" + chr(92) + "n'"
assert old in txt, 'introuvable'
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok players join')
