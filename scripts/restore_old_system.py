# -*- coding: utf-8 -*-
"""Restaure l'ancien système : un seul compteur commandant pleine largeur + picker de sélection."""
import re

old_raw = open('scripts/old_panel2.dart', encoding='utf-8', newline='').read().replace('\r\n', '\n')

def extract(txt, start_marker, end_marker):
    i = txt.find(start_marker)
    assert i != -1, start_marker
    j = txt.find(end_marker, i)
    assert j != -1, end_marker
    return txt[i:j]

# anciennes classes
old_received_pick = extract(old_raw, '/// Un commandant adverse à la fois', 'class _CmdTick extends StatelessWidget {')
# _CmdTick ancien : de 'class _CmdTick' jusqu'à la prochaine classe top-level suivante
i = old_raw.find('class _CmdTick extends StatelessWidget {')
j = old_raw.find('\nclass ', i + 10)
old_cmd_tick = old_raw[i:j]

f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) remplace _CmdTick courant par l'ancien (avec note/expand), en patchant les noms (marqueurs)
new_tick = old_cmd_tick
new_tick = new_tick.replace(
    "        (isGenericCommanderName(commander.name) ? owner.name : commander.name);",
    "        (isGenericCommanderName(commander.name)\n            ? displayPlayerName(owner.name)\n            : displayCommanderName(commander.name));")
new_tick = new_tick.replace(
    "                        label: isGenericCommanderName(commander.name)\n                            ? 'Cdt'\n                            : commander.name,",
    "                        label: isGenericCommanderName(commander.name)\n                            ? context.t('cmd_abbrev')\n                            : displayCommanderName(commander.name),")
# clé stable sur le tick du picker (pour les tests)
new_tick = new_tick.replace(
    "    return _CmdTick(\n      controller: widget.controller,",
    "    return _CmdTick(\n      key: ValueKey('cmd-tick-${seat.id}-${hit.commander.id}'),\n      controller: widget.controller,")
assert 'displayPlayerName(owner.name)' in new_tick

i = txt.find('class _CmdTick extends StatelessWidget {')
assert i != -1
j = txt.find('\nclass ', i + 10)
assert j != -1
# il y a showCommanderPicker avant _CmdTick ; on garde tout avant _CmdTick, on remplace la classe
txt = txt[:i] + new_tick + txt[j + 1:]

# 2) remet le picker _ReceivedPick (avant _CmdTick), avec noms traduits
new_pick = old_received_pick
# le picker utilisait déà commanderChipLabel (ok) ; on s'assure du key sur le tick
i = txt.find('class _CmdTick extends StatelessWidget {')
txt = txt[:i] + new_pick + txt[i:]

# 3) restaure le routage picker dans la bande
old_routing = """          Expanded(
            child: received && incoming.length == 1
                ? _CmdTick("""
assert old_routing in txt
# trouve le bloc entier du ternaire et le remplace par la version picker
start = txt.find(old_routing)
end_marker = '                : ListView('
k = txt.find(end_marker, start)
assert k != -1
# reconstruit : Expanded(child: received && incoming.isNotEmpty ? _ReceivedPick(...) : ListView(
picker_call = """          Expanded(
            child: received && incoming.isNotEmpty
                ? _ReceivedPick(
                    controller: controller,
                    haptic: haptic,
                    seat: seat,
                    incoming: incoming,
                  )
                : ListView("""
txt = txt[:start] + picker_call + txt[k + len(end_marker):]

# supprime le showCommanderPicker isolé (désormais inutile, le picker est _ReceivedPick)
# (on le laisse s'il est référencé ailleurs ; sinon l'analyzer dira)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok ancien système restauré')
