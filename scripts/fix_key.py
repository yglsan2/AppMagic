# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """class _CmdTick extends StatelessWidget {
  const _CmdTick({
    required this.controller,"""
new = """class _CmdTick extends StatelessWidget {
  const _CmdTick({
    super.key,
    required this.controller,"""
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok super.key')
