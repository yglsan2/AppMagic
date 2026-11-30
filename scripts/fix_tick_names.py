# -*- coding: utf-8 -*-
"""Compteurs reçus : nom distinct par commandant (partners), sinon 'Cdt'."""
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# libellé : si le propriétaire a 2 commandants (partner), on montre lequel
label_expr = """hit.owner.commanders.length > 1
                          ? commanderChipLabel(hit.owner, hit.commander)
                          : context.t('cmd_abbrev')"""

# 1) boucle (plusieurs adversaires)
old1 = "                      label: context.t('cmd_abbrev'),\n                      onChoose: () => showCommanderPicker("
new1 = "                      label: " + label_expr + ",\n                      onChoose: () => showCommanderPicker("
assert old1 in txt, 'boucle'
txt = txt.replace(old1, new1, 1)

# 2) cas unique pleine largeur
old2 = "                    label: context.t('cmd_abbrev'),\n                    expand: true,"
new2 = "                    label: incoming.first.owner.commanders.length > 1\n                        ? commanderChipLabel(\n                            incoming.first.owner, incoming.first.commander)\n                        : context.t('cmd_abbrev'),\n                    expand: true,"
assert old2 in txt, 'cas unique'
txt = txt.replace(old2, new2, 1)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok noms distincts')
