# -*- coding: utf-8 -*-
"""Vérification l10n complète:
1. clés tt()/t() utilisées dans lib/ -> présentes dans catalog_fr (sinon fallback = clé affichée)
2. placeholders {..} des valeurs fr/en/lv -> couverts par les vars passées à tt()
3. clés des catalogues jamais utilisées (orphelines, info)
4. valeurs vides ou identiques au fr suspectes en en/lv
"""
import re, os

def load(path):
    d = {}
    pat = re.compile(r"^\s*'((?:[^'\\]|\\.)*)'\s*:\s*'((?:[^'\\]|\\.)*)'\s*,?\s*$", re.M)
    txt = open(path, encoding='utf-8', newline='').read()
    for m in pat.finditer(txt):
        d[m.group(1).replace("\\'", "'").replace('\\\\', '\\')] = m.group(2).replace("\\'", "'").replace('\\\\', '\\')
    return d

fr = load('lib/l10n/catalog_fr.dart')
en = load('lib/l10n/catalog_en.dart')
lv = load('lib/l10n/catalog_lv.dart')

# --- 1. clés utilisées ---
used = {}  # key -> [(file, line, vars)]
call_pat = re.compile(r"\b(?:tt|context\.t|t)\(\s*'((?:[^'\\]|\\.)*)'\s*(?:,\s*\{([^}]*)\})?\s*\)")
for dirpath, dirnames, filenames in os.walk('lib'):
    if 'l10n' in dirpath.split(os.sep):
        continue
    for fn in filenames:
        if not fn.endswith('.dart'):
            continue
        path = os.path.join(dirpath, fn)
        txt = open(path, encoding='utf-8').read()
        for i, line in enumerate(txt.splitlines(), 1):
            for m in call_pat.finditer(line):
                key = m.group(1).replace("\\'", "'")
                vars_src = m.group(2) or ''
                used.setdefault(key, []).append((path, i, vars_src))

missing = sorted(k for k in used if k not in fr)
print(f"1) clés utilisées: {len(used)}, absentes du catalogue fr: {len(missing)}")
for k in missing:
    for path, i, v in used[k][:3]:
        print(f"   MANQUANTE {k}  <- {path}:{i}")

# --- 2. placeholders ---
ph_pat = re.compile(r'\{([a-zA-Z0-9_]+)\}')
bad_ph = 0
for key, occ in used.items():
    if key not in fr:
        continue
    need = set(ph_pat.findall(fr[key]))
    if not need:
        continue
    for path, i, vars_src in occ:
        given = set(re.findall(r"'([a-zA-Z0-9_]+)'\s*:", vars_src))
        miss = need - given
        if miss:
            bad_ph += 1
            print(f"2) PLACEHOLDER MANQUANT {key}: besoin {sorted(need)}, fourni {sorted(given)} <- {path}:{i}")
print(f"2) appels avec placeholders manquants: {bad_ph}")

# cohérence des placeholders entre fr/en/lv
inc = 0
for k in fr:
    a = set(ph_pat.findall(fr.get(k, '')))
    b = set(ph_pat.findall(en.get(k, '')))
    c = set(ph_pat.findall(lv.get(k, '')))
    if a != b or a != c:
        inc += 1
        print(f"   INCOHÉRENT {k}: fr={sorted(a)} en={sorted(b)} lv={sorted(c)}")
print(f"   clés avec placeholders incohérents entre langues: {inc}")

# --- 3. orphelines (info) ---
orph = [k for k in fr if k not in used]
print(f"3) clés catalog_fr jamais référencées en dur (peut être dynamique): {len(orph)}")

# --- 4. vides / identiques suspects ---
def ok_same(v):
    if re.fullmatch(r'[0-9+\-−/ %.:;()]*', v or ''):
        return True
    if re.fullmatch(r'[A-Z]{2,6}', v or ''):
        return True
    if v in ('LifeStack', 'KO', 'PV', 'Cdt', 'MTG', 'Menu', 'Animations', 'Animation', 'Poison', 'Initiative',
             'Options', 'Auto', 'Table', 'Format', 'Formats', 'Mana', 'Pause', 'Radiation', 'Concession',
             'Commander (EDH)', 'Duel Commander', 'Jumpstart', 'Stats & export', 'Abandon', 'Commander', 'Notes',
             'Actions', 'Note', 'Search', 'Undo', 'Close'):
        return True
    if re.match(r'^[A-ZÀ-Ü][a-zà-ü]+( [A-ZÀ-Ü][a-zà-ü]+)*$', v or '') and ' ' in v:  # noms propres
        return True
    return False

for lang, cat in (('en', en), ('lv', lv)):
    empty = [k for k in fr if k in cat and not cat[k].strip()]
    same = [k for k in fr if k in cat and cat[k] == fr[k] and not ok_same(fr[k])]
    miss = [k for k in fr if k not in cat]
    print(f"4) {lang}: manquantes={len(miss)} vides={len(empty)} identiques-au-fr-suspectes={len(same)}")
    for k in miss[:20]:
        print(f"   MANQUANTE {lang} {k}: {fr[k]!r}")
    for k in empty[:20]:
        print(f"   VIDE {lang} {k}")
    for k in same[:40]:
        print(f"   IDENTIQUE {lang} {k}: {fr[k]!r}")

# clés en/lv absentes de fr
for lang, cat in (('en', en), ('lv', lv)):
    extra = [k for k in cat if k not in fr]
    if extra:
        print(f"   {lang}: {len(extra)} clés orphelines (absentes de fr): {extra[:10]}")
print("OK")
