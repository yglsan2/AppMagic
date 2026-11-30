# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

old1 = """    this.onChoose,
  });"""
new1 = """    this.onChoose,
    this.expand = false,
  });"""
assert old1 in txt
txt = txt.replace(old1, new1, 1)

old2 = """  final void Function(int delta) onDelta;
"""
new2 = """  final void Function(int delta) onDelta;
  /// Remplit la largeur du bandeau (4 joueurs téléphone).
  final bool expand;
"""
assert old2 in txt
txt = txt.replace(old2, new2, 1)

old3 = """      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
        child: labelBlock,
      ),
    );"""
new3 = """      child: expand
          ? labelBlock
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: labelBlock,
            ),
    );"""
assert old3 in txt
txt = txt.replace(old3, new3, 1)

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok expand restauré')
