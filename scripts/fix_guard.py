# -*- coding: utf-8 -*-
f = 'lib/domain/game_controller.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """    for (final entry in lifeBefore.entries) {
      final player = playerById(entry.key);
      if (player.life != entry.value) {"""
new = """    for (final entry in lifeBefore.entries) {
      // Joueur parti entre-temps : on ignore cette entrée (sinon StateError).
      if (game.indexOf(entry.key) < 0) continue;
      final player = playerById(entry.key);
      if (player.life != entry.value) {"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok guard')
