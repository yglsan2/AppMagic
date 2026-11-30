# -*- coding: utf-8 -*-
"""Compteur commandant reçu : pleine largeur si un seul commandant adverse."""
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

def rep(old, new):
    global txt
    assert old in txt, 'INTROUVABLE: ' + old[:70]
    txt = txt.replace(old, new, 1)

# 1) _CmdTick : ré-ajoute le param expand
rep("""    this.label,
    this.onChoose,
  });""",
    """    this.label,
    this.onChoose,
    this.expand = false,
  });""")
rep("""  final String? label;
  final VoidCallback? onChoose;
  final void Function(int delta) onDelta;""",
    """  final String? label;
  final VoidCallback? onChoose;
  final void Function(int delta) onDelta;
  /// Remplit toute la largeur du bandeau (un seul commandant adverse).
  final bool expand;""")
rep("""      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
        child: labelBlock,
      ),
    );""",
    """      child: expand
          ? labelBlock
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: labelBlock,
            ),
    );""")
rep("      double w(double fallback) => fallback;",
    "      double w(double fallback) => expand ? usedStep : fallback;")
rep("            width: null,", "            width: expand ? double.infinity : null,")
rep("              mainAxisSize: MainAxisSize.min,",
    "              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,")
rep("                middle,", "                expand ? Expanded(child: middle) : middle,")
rep("""    return row(0);
  }""",
    """    if (!expand) return row(0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        // Si l'espace est très restreint (< 130px), masquer les boutons ±5
        // pour éviter tout overflow et garder − / libellé / + confortables.
        final showJumps = maxW >= 130;
        final buttonsCount = showJumps ? 4 : 2;
        final step = ((maxW - 44) / buttonsCount).clamp(20.0, 44.0).toDouble();
        return row(step, showJumps: showJumps);
      },
    );
  }""")

# 2) branche received : un seul commandant -> tick pleine largeur (hors ListView)
rep("""          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (received)
                for (final hit in incoming)""",
    """          Expanded(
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
                    taken:
                        seat.damageTaken[incoming.first.commander.id] ?? 0,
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
                for (final hit in incoming)""")

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok pleine largeur')
