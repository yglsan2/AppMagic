# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """    return row(0);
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
  }"""
new = """    return row(0);
  }"""
assert old in txt, 'bloc mort introuvable'
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok code mort supprimé')
