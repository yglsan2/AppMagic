# -*- coding: utf-8 -*-
"""Fiche carte : ajoute le texte oracle original anglais à côté du texte imprimé."""
f = 'lib/ui/tools/card_search_screen.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

def rep(old, new):
    global txt
    assert old in txt, 'INTROUVABLE: ' + old[:70]
    txt = txt.replace(old, new, 1)

# 1) _CardHit : champ oracleEn
rep("""    required this.price,
    this.power,""",
    """    required this.price,
    this.oracleEn = '',
    this.power,""")
rep("""  final String price;
  final String? power;""",
    """  final String price;
  final String oracleEn;
  final String? power;""")

# 2) mapping depuis ScryfallCard
rep("""              price: card.priceLabel,
              power: card.power,""",
    """              price: card.priceLabel,
              oracleEn: card.oracleText,
              power: card.power,""")

# 3) tile : section texte original anglais (si différent du texte affiché)
rep("""                if (meta.isNotEmpty) '${tt('d_card_details')} :\\\\n${meta.join('\\\\n')}',
                hit.oracle,""",
    """                if (meta.isNotEmpty) '${tt('d_card_details')} :\\\\n${meta.join('\\\\n')}',
                if (hit.oracle.isNotEmpty)
                  '${tt('d_oracle_fr')} :\\\\n${hit.oracle}',
                if (hit.oracleEn.trim().isNotEmpty &&
                    hit.oracleEn.trim() != hit.oracle.trim())
                  '${tt('d_oracle_en')} :\\\\n${hit.oracleEn}',""")

if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok oracle EN')
