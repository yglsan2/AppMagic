# -*- coding: utf-8 -*-
f = 'lib/ui/tools/card_search_screen.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

def rep(old, new):
    global txt
    assert old in txt, 'INTROUVABLE: ' + repr(old[:70])
    txt = txt.replace(old, new, 1)

rep(r"""    required this.price,
    this.power,""",
    r"""    required this.price,
    this.oracleEn = '',
    this.power,""")
rep(r"""  final String price;
  final String? power;""",
    r"""  final String price;
  final String oracleEn;
  final String? power;""")
rep(r"""              price: card.priceLabel,
              power: card.power,""",
    r"""              price: card.priceLabel,
              oracleEn: card.oracleText,
              power: card.power,""")
rep(r"""                if (meta.isNotEmpty) '${tt('d_card_details')} :\\n${meta.join('\\n')}',
                hit.oracle,""",
    r"""                if (meta.isNotEmpty) '${tt('d_card_details')} :\\n${meta.join('\\n')}',
                if (hit.oracle.isNotEmpty)
                  '${tt('d_oracle_fr')} :\\n${hit.oracle}',
                if (hit.oracleEn.trim().isNotEmpty &&
                    hit.oracleEn.trim() != hit.oracle.trim())
                  '${tt('d_oracle_en')} :\\n${hit.oracleEn}',""")

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok oracle EN')
