# -*- coding: utf-8 -*-
"""Compteur commandant reçu : pleine largeur quand un seul commandant adverse
(comme avant), liste horizontale sinon."""
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

pairs = [
    ("""    this.label,
    this.onChoose,
  });""",
     """    this.label,
    this.onChoose,
    this.expand = false,
  });"""),
    ("""  final String? label;
  final VoidCallback? onChoose;""",
     """  final String? label;
  final VoidCallback? onChoose;
  /// Remplit toute la largeur du bandeau (un seul commandant adverse).
  final bool expand;"""),
    ("""      child: ConstrainedBox(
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
    );"""),
    ("      double w(double fallback) => fallback;",
     "      double w(double fallback) => expand ? usedStep : fallback;"),
    ("            width: null,", "            width: expand ? double.infinity : null,"),
    ("              mainAxisSize: MainAxisSize.min,",
     "              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,"),
    ("                middle,", "                expand ? Expanded(child: middle) : middle,"),
    ("    return row(0);\n  }",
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
  }"""),
]
for old, new in pairs:
    assert old in txt, old[:60]
    txt = txt.replace(old, new, 1)

# branche received : un seul commandant adverse -> pleine largeur
old2 = """                      label: context.t('cmd_abbrev'),
                      onChoose: () => showCommanderPicker("""
new2 = """                      label: context.t('cmd_abbrev'),
                      expand: incoming.length == 1,
                      onChoose: () => showCommanderPicker("""
assert old2 in txt
txt = txt.replace(old2, new2, 1)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok pleine largeur restaurée')
