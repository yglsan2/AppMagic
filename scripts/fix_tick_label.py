# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) branche received : libellé traduit comme avant (Cdt/Cmd/Kom), nom re-traduit
old1 = """                    child: _CmdTick(
                      controller: controller,
                      haptic: haptic,
                      owner: hit.owner,
                      commander: hit.commander,
                      defender: seat,
                      taken: seat.damageTaken[hit.commander.id] ?? 0,"""
new1 = """                    child: _CmdTick(
                      controller: controller,
                      haptic: haptic,
                      owner: hit.owner,
                      commander: hit.commander,
                      defender: seat,
                      label: isGenericCommanderName(hit.commander.name)
                          ? context.t('cmd_abbrev')
                          : displayCommanderName(hit.commander.name),
                      taken: seat.damageTaken[hit.commander.id] ?? 0,"""
assert old1 in txt
txt = txt.replace(old1, new1)

# 2) _CmdTick : nom par défaut = nom du propriétaire traduit, sinon nom de commandant traduit
old2 = """    final name = label ??
        (isGenericCommanderName(commander.name) ? owner.name : commander.name);"""
new2 = """    final name = label ??
        (isGenericCommanderName(commander.name)
            ? displayPlayerName(owner.name)
            : displayCommanderName(commander.name));"""
assert old2 in txt
txt = txt.replace(old2, new2)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok labels _CmdTick')
