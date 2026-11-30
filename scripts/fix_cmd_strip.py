# -*- coding: utf-8 -*-
"""Bande commandant : tous les compteurs visibles (plus de picker « Choisir »),
libellé 'Cdt' traduit via cmd_abbrev, nom de commandant re-traduit."""
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

old = """            child: received && incoming.isNotEmpty
                ? _ReceivedPick(
                    controller: controller,
                    haptic: haptic,
                    seat: seat,
                    incoming: incoming,
                  )
                : ListView("""
new = """            child: ListView("""
assert old in txt, 'ternary introuvable'
txt = txt.replace(old, new)

old2 = """                        label: isGenericCommanderName(commander.name)
                            ? 'Cdt'
                            : commander.name,"""
new2 = """                        label: isGenericCommanderName(commander.name)
                            ? context.t('cmd_abbrev')
                            : displayCommanderName(commander.name),"""
assert old2 in txt, 'label introuvable'
txt = txt.replace(old2, new2)

# supprime la classe _ReceivedPick devenue inutile
start = txt.find("/// Un commandant adverse à la fois. Le nom ouvre la liste des autres.")
end = txt.find('class _CmdTick extends StatelessWidget {')
assert start != -1 and end != -1 and start < end, 'classe _ReceivedPick introuvable'
txt = txt[:start] + txt[end:]

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok strip + _ReceivedPick supprimé')
