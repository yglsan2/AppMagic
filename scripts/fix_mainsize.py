# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) ligne 426 (dialogue coach, classe sans expand) : restaure min
old1 = "                        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,"
assert old1 in txt
txt = txt.replace(old1, "                        mainAxisSize: MainAxisSize.min,", 1)

# 2) dans _CmdTick.row : applique la variante expand
row_start = txt.find('Widget row(double usedStep')
seg = txt[row_start:row_start + 3000]
old2 = "              mainAxisSize: MainAxisSize.min,"
assert old2 in seg, 'row mainAxisSize introuvable'
seg2 = seg.replace(old2, "              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,", 1)
txt = txt[:row_start] + seg2 + txt[row_start + 3000:]

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok mainAxisSize corrigé')
