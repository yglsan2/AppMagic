# -*- coding: utf-8 -*-
import re
raw = open('lib/l10n/catalog_lv.dart', encoding='utf-8', newline='').read()
txt = raw.replace('\r\n', '\n')
entries = re.findall(r"'([^']+)': '((?:[^'\\]|\\.)*)'", txt)
fr_chars = re.compile(r'[éèêëàâpiùôœæ]')
fr_words = re.compile(r'\b(joueur|joueurs|partie|manche|gagne|gagnent|perd|perdent|points de vie|victoire|défaite|reprendre|abandonner|commandant|tableau|siège|tournoi|lancer|commencer|joue)\b', re.I)
hits = []
for k, v in entries:
    if fr_chars.search(v) or fr_words.search(v):
        hits.append((k, v))
print('suspects lv:', len(hits))
for k, v in hits[:60]:
    print(k, '=>', v[:90])
