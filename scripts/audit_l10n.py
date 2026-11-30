import re, sys

def parse(path):
    d = {}
    pat = re.compile(r"^\s*'((?:[^'\\]|\\.)*)'\s*:\s*'((?:[^'\\]|\\.)*)'\s*,?\s*$")
    with open(path, encoding='utf-8') as f:
        for line in f:
            m = pat.match(line.rstrip('\n').rstrip('\r'))
            if m:
                k = m.group(1).replace("\\'", "'").replace('\\\\', '\\')
                v = m.group(2).replace("\\'", "'").replace('\\\\', '\\')
                d[k] = v
    return d

base = 'lib/l10n/'
fr = parse(base + 'catalog_fr.dart')
en = parse(base + 'catalog_en.dart')
lv = parse(base + 'catalog_lv.dart')

print(f"fr={len(fr)} en={len(en)} lv={len(lv)}")

def report(name, cat):
    missing = [k for k in fr if k not in cat]
    same = [k for k in fr if k in cat and cat[k] == fr[k] and not _ok_same(k, fr[k])]
    empty = [k for k in fr if k in cat and not cat[k].strip()]
    print(f"\n=== {name}: manquantes={len(missing)} identiques-au-fr={len(same)} vides={len(empty)}")
    for k in missing[:200]:
        print(f"  MANQUANTE {k}: {fr[k]!r}")
    for k in same[:400]:
        print(f"  IDENTIQUE {k}: {fr[k]!r}")
    for k in empty[:50]:
        print(f"  VIDE {k}")

def _ok_same(k, v):
    # valeurs legitimement identiques quelle que soit la langue
    if v in ('LifeStack', 'KO', 'PV', 'Cdt', 'MTG'):
        return True
    if re.fullmatch(r'[0-9+\-−/ ]+', v):
        return True
    if re.fullmatch(r'[A-Z]{2,4}', v):
        return True
    return False

report('EN', en)
report('LV', lv)

# cles presentes dans en/lv mais pas dans fr (orphelines)
orph_en = [k for k in en if k not in fr]
orph_lv = [k for k in lv if k not in fr]
print(f"\norphelines en={len(orph_en)} lv={len(orph_lv)}")
for k in orph_en[:50]: print("  ORPH_EN", k)
for k in orph_lv[:50]: print("  ORPH_LV", k)
