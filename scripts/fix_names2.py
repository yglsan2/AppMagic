# -*- coding: utf-8 -*-
"""Passe 2 : noms de joueurs traduits partout + resumeLabel réactif + regex sans espace."""
import re, os

ROOT = 'lib'
VARS = ('player', 'winner', 'active', 'monarch', 'attacker', 'target',
        'spotlight', 'record', 'incoming', 'leaving', 'peer', 'seat', 'p')
VAR_RE = r'(?:' + '|'.join(VARS) + r')(?:\[[A-Za-z_]\w*\])?'

def crlf_edit(path, fn):
    raw = open(path, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    new, n = fn(txt)
    if n:
        if crlf:
            new = new.replace('\n', '\r\n')
        open(path, 'w', encoding='utf-8', newline='').write(new)
    return n

def generic(txt):
    n = 0
    out = []
    for line in txt.split('\n'):
        if 'displayPlayerName' in line:
            out.append(line); continue
        orig = line
        # 1) interpolation '${player.name}' / '${players[i].name}'
        line = re.sub(r'\$\{(' + VAR_RE + r')\.name\}',
                      r'${displayPlayerName(\1.name)}', line)
        # 2) Text(player.name) / Text(players[i].name)
        line = re.sub(r'Text\((' + VAR_RE + r')\.name\)',
                      r'Text(displayPlayerName(\1.name))', line)
        # 3) tt vars à clé quotée : {'v0': player.name}  (seulement si tt/t/flash/commit sur la ligne)
        if re.search(r'\btt\(|\.t\(|flash\(|_commit', line):
            line = re.sub(r"([{,]\s*'[A-Za-z0-9_]+'\s*:\s*)((?:" + VAR_RE + r"))\.name\b",
                          r"\1displayPlayerName(\2.name)", line)
            # 4) tt vars à clé nue v0: player.name
            line = re.sub(r"([{,]\s*v\d+\s*:\s*)((?:" + VAR_RE + r"))\.name\b",
                          r"\1displayPlayerName(\2.name)", line)
        # 5) ?? player.name
        line = re.sub(r'\?\? (' + VAR_RE + r')\.name\b',
                      r'?? displayPlayerName(\1.name)', line)
        # 6) .map((x) => x.name)
        def mapfix(m):
            v = m.group(1)
            return '.map((' + v + ') => displayPlayerName(' + v + '.name))' if v in VARS else m.group(0)
        line = re.sub(r'\.map\(\((\w+)\) => \1\.name\)', mapfix, line)
        if line != orig:
            n += 1
        out.append(line)
    return '\n'.join(out), n

files = []
for dirpath, _, names in os.walk(os.path.join(ROOT, 'ui')):
    for name in names:
        if name.endswith('.dart'):
            files.append(os.path.join(dirpath, name))
files += ['lib/domain/game_controller.dart', 'lib/domain/models.dart',
          'lib/domain/recap.dart', 'lib/domain/play_structure.dart']

total = 0
for f in files:
    n = crlf_edit(f, generic)
    total += n
    if n:
        print(f, n)
print('lignes modifiées:', total)

# --- imports models.dart manquants ---
for f in files:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'displayPlayerName' in raw and 'domain/models.dart' not in raw and f != 'lib/domain/models.dart':
        crlf = '\r\n' in raw
        txt = raw.replace('\r\n', '\n')
        lines = txt.split('\n')
        idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
        lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/domain/models.dart';")
        txt = '\n'.join(lines)
        if crlf:
            txt = txt.replace('\n', '\r\n')
        open(f, 'w', encoding='utf-8', newline='').write(txt)
        print('+import models:', f)
