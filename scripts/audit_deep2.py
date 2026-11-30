# -*- coding: utf-8 -*-
import re, os

files = []
for dirpath, _, names in os.walk('lib'):
    for n in names:
        if n.endswith('.dart'):
            files.append(os.path.join(dirpath, n))

src_by_file = {}
src = ''
for p in files:
    t = open(p, encoding='utf-8', newline='').read().replace('\r\n', '\n')
    src_by_file[p] = t
    src += t

# fichiers jamais importés (chemin package correct)
dead = []
for p in files:
    pkg = 'package:mtg_table/' + p.replace(os.sep, '/')[len('lib/'):-len('.dart')]
    if ("'" + pkg + "'") not in src and pkg != 'package:mtg_table/main':
        dead.append(pkg)
print('fichiers jamais importés:', dead)

# fonctions utilitaires dupliquées (même nom, fichiers différents, hors classes privées)
funcs = {}
for p, t in src_by_file.items():
    for m in re.finditer(r'^(?:String|int|bool|double|Duration|Color|Widget|void)\s+(_?\w+)\(', t, re.M):
        funcs.setdefault(m.group(1), []).append(p)
print()
print('fonctions top-level présentes dans plusieurs fichiers:')
for k, v in sorted(funcs.items()):
    if len(set(v)) > 1:
        print('  ', k, '->', sorted(set(v)))

# corps de fonctions quasi identiques (même signature + même 1ère ligne)
bodies = {}
for p, t in src_by_file.items():
    for m in re.finditer(r'^(?:String|int|bool|double|Duration|void)\s+(_?\w+)\([^)]*\)\s*(?:=>\s*([^;]+);|\{\s*([^}]{0,120}))', t, re.M):
        sig = (m.group(1), (m.group(2) or m.group(3) or '').strip()[:60])
        bodies.setdefault(sig, []).append(p)
print()
print('corps identiques (même nom + même expression):')
for (name, body), ps in bodies.items():
    if len(set(ps)) > 1 and body:
        print('  ', name, '|', body[:50], '->', sorted(set(ps)))
