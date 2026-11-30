# -*- coding: utf-8 -*-
f = 'lib/app_state.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """      final names = current.game.players
          .map((player) => player.name)
          .join(', ');
      resumeLabel = tt('d_resume', {'round': '${current.game.roundNumber}', 'names': names});"""
new = """      _parked = (
        round: current.game.roundNumber,
        names: [for (final p in current.game.players) p.name],
      );"""
assert old in txt, 'bloc park introuvable'
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok park()')
