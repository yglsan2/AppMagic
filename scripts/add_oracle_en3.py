# -*- coding: utf-8 -*-
f = 'lib/ui/tools/card_search_screen.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
lines = txt.split('\n')

# 1) _CardHit : champ oracleEn (après 'required this.price,')
for i, l in enumerate(lines):
    if l.strip() == 'required this.price,':
        lines.insert(i + 1, "    this.oracleEn = '',")
        break
else:
    raise SystemExit('price introuvable')
# champ
for i, l in enumerate(lines):
    if l.strip() == 'final String price;':
        lines.insert(i + 1, '  final String oracleEn;')
        break
else:
    raise SystemExit('field price introuvable')

# 2) mapping
for i, l in enumerate(lines):
    if l.strip() == 'price: card.priceLabel,':
        lines.insert(i + 1, '              oracleEn: card.oracleText,')
        break
else:
    raise SystemExit('map introuvable')

# 3) tile : insère les sections oracle avant 'hit.oracle,'
bs = chr(92)  # backslash
for i, l in enumerate(lines):
    if l.strip() == 'hit.oracle,':
        indent = l[:len(l) - len(l.lstrip())]
        lines[i:i] = [
            indent + "if (hit.oracle.isNotEmpty)",
            indent + "  '${tt('d_oracle_fr')} :" + bs + bs + "n${hit.oracle}',",
            indent + 'if (hit.oracleEn.trim().isNotEmpty &&',
            indent + '    hit.oracleEn.trim() != hit.oracle.trim())',
            indent + "  '${tt('d_oracle_en')} :" + bs + bs + "n${hit.oracleEn}',",
        ]
        break
else:
    raise SystemExit('hit.oracle introuvable')

txt = '\n'.join(lines)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok oracle EN (line-based)')
