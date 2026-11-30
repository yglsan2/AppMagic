# -*- coding: utf-8 -*-
def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    if old not in txt:
        print('SKIP', f, repr(old[:70])); return
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f, repr(old[:55]))

edit('lib/ui/night/night_start_sheet.dart',
     "Text(\n              'Rejoindre / fusionner',",
     "Text(\n              tt('d_rejoindre_fusionner'),")
edit('lib/ui/night/night_stats_sheet.dart',
     "Text(\n                  'Classement',",
     "Text(\n                  tt('s_classement_8bf7f9'),")
# retire la clé inutilisée
for c in ['fr', 'en', 'lv']:
    f = f'lib/l10n/catalog_{c}.dart'
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    lines = [l for l in txt.split('\n') if "'d_classement_titre'" not in l]
    txt = '\n'.join(lines)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok remove key', c)
# imports tt.dart si manquants
for f in ['lib/ui/night/night_start_sheet.dart', 'lib/ui/night/night_stats_sheet.dart']:
    raw = open(f, encoding='utf-8', newline='').read()
    if 'tt(' in raw and "l10n/tt.dart" not in raw:
        crlf = '\r\n' in raw
        txt = raw.replace('\r\n', '\n')
        lines = txt.split('\n')
        idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
        lines.insert(idxs[-1] + 1 if idxs else 0, "import 'package:mtg_table/l10n/tt.dart';")
        txt = '\n'.join(lines)
        if crlf: txt = txt.replace('\n', '\r\n')
        open(f, 'w', encoding='utf-8', newline='').write(txt)
        print('+import tt:', f)
print('done')
