# -*- coding: utf-8 -*-
"""Compteurs reçus : tous visibles en liste + tap -> dialogue de choix (labels Cdt X · Y)."""
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# 1) ticks reçus : clé stable + onChoose -> picker
old = """                if (received)
                for (final hit in incoming)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _CmdTick(
                      controller: controller,
                      haptic: haptic,
                      owner: hit.owner,
                      commander: hit.commander,
                      defender: seat,
                      label: context.t('cmd_abbrev'),
                      taken: seat.damageTaken[hit.commander.id] ?? 0,"""
new = """                if (received)
                for (final hit in incoming)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _CmdTick(
                      key: ValueKey('cmd-tick-${seat.id}-${hit.commander.id}'),
                      controller: controller,
                      haptic: haptic,
                      owner: hit.owner,
                      commander: hit.commander,
                      defender: seat,
                      label: context.t('cmd_abbrev'),
                      onChoose: () => showCommanderPicker(
                            context,
                            controller: controller,
                            seat: seat,
                            incoming: incoming,
                          ),
                      taken: seat.damageTaken[hit.commander.id] ?? 0,"""
assert old in txt, 'bloc received introuvable'
txt = txt.replace(old, new)

# 2) fonction picker (dialogue des commandants reçus avec leurs compteurs)
anchor = 'class _CmdTick extends StatelessWidget {'
picker = """/// Dialogue de choix d'un commandant adverse : libellé + compteur de dégâts.
Future<void> showCommanderPicker(
  BuildContext context, {
  required GameController controller,
  required Player seat,
  required List<({Player owner, Commander commander})> incoming,
}) async {
  final game = controller.game;
  await showSeatDialog<String>(
    context,
    builder: (dialogContext) => AlertDialog(
      title: Text(tt('setup_default_commander')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final hit in incoming)
            ListTile(
              dense: true,
              title: Text(commanderChipLabel(hit.owner, hit.commander)),
              trailing: Text(
                '${seat.damageTaken[hit.commander.id] ?? 0}/${game.commanderThreshold}',
              ),
              onTap: () => Navigator.pop(dialogContext, hit.commander.id),
            ),
        ],
      ),
    ),
  );
}

"""
assert anchor in txt
txt = txt.replace(anchor, picker + anchor, 1)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok picker')
