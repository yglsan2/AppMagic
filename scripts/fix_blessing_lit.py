# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """          kind: OptionMarkKind.blessing,
          label: tt('label_citys_blessing'),
          active: true,"""
new = """          kind: OptionMarkKind.blessing,
          label: tt('label_citys_blessing'),
          active: player.blessing,"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok blessing lit réactif')
