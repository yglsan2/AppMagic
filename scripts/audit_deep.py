# -*- coding: utf-8 -*-
"""Audit : clés orphelines réelles, doublons de fonctions, fichiers morts."""
import re, os

def load(p):
    txt = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    return dict(re.findall(r"'([^']+)': '((?:[^'\\]|\\.)*)'", txt))

fr = load('lib/l10n/catalog_fr.dart')
src = ''
for dirpath, _, names in os.walk('lib'):
    for n in names:
        if n.endswith('.dart'):
            src += open(os.path.join(dirpath, n), encoding='utf-8', newline='').read().replace('\r\n', '\n')

# préfixes générés dynamiquement
dyn_prefix = ('format_', 'tip_', 'anim_', 'label_', 's_anim_', 'bar_')
dyn_exact = set()
for m in re.findall(r"tt\('([^']+)'", src):
    dyn_exact.add(m)
# clés construites par concaténation : format_${name}_label etc.
dyn_patterns = [r'^format_\w+_(label|detail|help)$']
orphans = []
for k in fr:
    if k in src:
        continue
    if any(k.startswith(p) for p in dyn_prefix):
        continue
    if any(re.match(p, k) for p in dyn_patterns):
        continue
    orphans.append(k)
print('orphelines réelles:', len(orphans))
for k in orphans[:40]:
    print('  ', k, '=>', fr[k][:60])

# doublons de fonctions utilitaires
print()
funcs = {}
for dirpath, _, names in os.walk('lib'):
    for n in names:
        if not n.endswith('.dart'):
            continue
        p = os.path.join(dirpath, n)
        txt = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
        for m in re.finditer(r'^(?:String|int|bool|double|Duration|Color|Widget|void|Future<\w+>)\s+(\w+)\(', txt, re.M):
            funcs.setdefault(m.group(1), []).append(p)
dups = {k: v for k, v in funcs.items() if len(v) > 1 and not k.startswith('_')}
# garder seulement les utilitaires connues
interesting = {k: v for k, v in dups.items() if any(s in k.lower() for s in ['format', 'duration', 'clamp', 'label', 'name', 'tag', 'initial', 'color', 'life'])}
print('fonctions présentes dans plusieurs fichiers:')
for k, v in sorted(interesting.items()):
    print('  ', k, '->', v)

# fichiers lib jamais importés
allfiles = []
for dirpath, _, names in os.walk('lib'):
    for n in names:
        if n.endswith('.dart'):
            allfiles.append(os.path.join(dirpath, n).replace('/', '.').replace('lib.', 'package:mtg_table/').replace('.dart', ''))
dead = []
for f in allfiles:
    imp = "'" + f + "'"
    if imp not in src and f != 'package:mtg_table/main.dart':
        dead.append(f)
print()
print('fichiers jamais importés:', dead)
