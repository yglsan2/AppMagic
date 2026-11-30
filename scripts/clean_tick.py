# -*- coding: utf-8 -*-
f = 'lib/ui/widgets/player_panel.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

for old, new in [
    ("    this.note,\n    this.onChoose,", "    this.onChoose,"),
    ("  final String? note;\n", ""),
    ("    this.expand = false,\n  });", "  });"),
    ("  /// Remplit la largeur du bandeau (4 joueurs téléphone).\n  final bool expand;\n", ""),
    ("    final line = note ?? (detail == null ? number : '$number · $detail');",
     "    final line = detail == null ? number : '$number · $detail';"),
    ("""    final middle = GestureDetector(
      onTap: onChoose ?? () => _openMemory(context),
      onLongPress: () => _openMemory(context),
      child: expand
          ? labelBlock
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: labelBlock,
            ),
    );""",
     """    final middle = GestureDetector(
      onTap: onChoose ?? () => _openMemory(context),
      onLongPress: () => _openMemory(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
        child: labelBlock,
      ),
    );"""),
]:
    assert old in txt, old[:50]
    txt = txt.replace(old, new)

# appels restants avec expand:/note: ?
import re
left = re.findall(r'(?:expand|note): [^,\n]+', txt)
print('appels restants:', left[:5])

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok clean')
