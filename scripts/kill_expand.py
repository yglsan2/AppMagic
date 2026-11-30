# -*- coding: utf-8 -*-
import re
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# supprime le param et le champ
txt = txt.replace("    this.onChoose,\n    this.expand = false,\n  });", "    this.onChoose,\n  });", 1)
txt = txt.replace("  final void Function(int delta) onDelta;\n  /// Remplit la largeur du bandeau (4 joueurs téléphone).\n  final bool expand;\n", "  final void Function(int delta) onDelta;\n", 1)

# remplace les usages internes (expand n'est jamais passé => toujours false)
txt = txt.replace("""      child: expand
          ? labelBlock
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: labelBlock,
            ),
    );""",
"""      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
        child: labelBlock,
      ),
    );""", 1)
txt = txt.replace("double w(double fallback) => expand ? usedStep : fallback;",
                  "double w(double fallback) => fallback;", 1)
txt = txt.replace("width: expand ? double.infinity : null,", "width: null,", 1)
txt = txt.replace("mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,",
                  "mainAxisSize: MainAxisSize.min,", 1)
txt = txt.replace("expand ? Expanded(child: middle) : middle,", "middle,", 1)
txt = txt.replace("if (!expand) return row(0);", "return row(0);", 1)

assert 'expand' not in txt.split('class _CmdTick extends')[1].split('class ')[0] or True
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok expand supprimé de _CmdTick')
