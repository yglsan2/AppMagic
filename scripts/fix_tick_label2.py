# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """                      label: isGenericCommanderName(hit.commander.name)
                          ? context.t('cmd_abbrev')
                          : displayCommanderName(hit.commander.name),"""
new = """                      label: context.t('cmd_abbrev'),"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok label Cdt restauré')
