# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) retire expand du tick de la boucle (il sera géré par le cas unique)
old0 = """                      label: context.t('cmd_abbrev'),
                      expand: incoming.length == 1,
                      onChoose: () => showCommanderPicker("""
new0 = """                      label: context.t('cmd_abbrev'),
                      onChoose: () => showCommanderPicker("""
assert old0 in txt
txt = txt.replace(old0, new0, 1)

# 2) cas unique : tick pleine largeur hors ListView
old = """          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (received)
                for (final hit in incoming)"""
new = """          Expanded(
            child: received && incoming.length == 1
                ? _CmdTick(
                    key: ValueKey(
                        'cmd-tick-${seat.id}-${incoming.first.commander.id}'),
                    controller: controller,
                    haptic: haptic,
                    owner: incoming.first.owner,
                    commander: incoming.first.commander,
                    defender: seat,
                    label: context.t('cmd_abbrev'),
                    expand: true,
                    onChoose: () => showCommanderPicker(
                          context,
                          controller: controller,
                          seat: seat,
                          incoming: incoming,
                        ),
                    taken: seat.damageTaken[incoming.first.commander.id] ?? 0,
                    remaining: game.commanderRemaining(
                      seat,
                      incoming.first.commander.id,
                    ),
                    onDelta: (delta) {
                      controller.addCommanderDamage(
                        defenderId: seat.id,
                        commanderId: incoming.first.commander.id,
                        delta: delta,
                      );
                      buzz(haptic);
                    },
                  )
                : ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (received)
                for (final hit in incoming)"""
assert old in txt, 'bloc Expanded introuvable'
txt = txt.replace(old, new, 1)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok restructure')
