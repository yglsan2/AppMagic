# -*- coding: utf-8 -*-
import re
raw = open('lib/l10n/catalog_lv.dart', encoding='utf-8', newline='').read()
txt = raw.replace('\r\n', '\n')
entries = re.findall(r"'([^']+)': '((?:[^'\\]|\\.)*)'", txt)
fr_chars = ['é', 'è', 'ç', 'à', 'ô', 'ù', 'œ', 'æ', 'î', 'â', 'ë']
fr_words = ['joueur', 'partie', 'manche', 'gagne', 'perd', 'victoire', 'défaite',
            'reprendre', 'abandonner', 'commandant', 'siège', 'lancer', 'commencer',
            'points de vie', 'pv', 'tour ', 'joue']
hits = []
for k, v in entries:
    vl = v.lower()
    if any(c in vl for c in fr_chars) or any(w in vl for w in fr_words):
        hits.append((k, v))
print('suspects lv:', len(hits))
for k, v in hits[:50]:
    print(k, '=>', v[:100])
