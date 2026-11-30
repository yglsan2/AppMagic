# -*- coding: utf-8 -*-
def edit(f, old, new, count=1):
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    assert old in txt, f + ' ' + old[:50]
    txt = txt.replace(old, new) if count == 0 else txt.replace(old, new, count)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok', f)

# clé chargement existante
edit('lib/ui/tools/card_search_screen.dart', "tt('s_chargement_0a3b8e')", "tt('s_lecture_304d18')")

# retire la clé ajoutée en trop
for c in ['fr', 'en', 'lv']:
    f = f'lib/l10n/catalog_{c}.dart'
    raw = open(f, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    txt = raw.replace('\r\n', '\n')
    lines = [l for l in txt.split('\n') if "'s_chargement_0a3b8e'" not in l]
    txt = '\n'.join(lines)
    if crlf: txt = txt.replace('\n', '\r\n')
    open(f, 'w', encoding='utf-8', newline='').write(txt)
    print('ok remove key', c)

# test : boPanel inutilisé -> on le retire
edit('test/widget_test.dart',
     """    final boPanel = find
        .ancestor(of: find.text('Bo'), matching: find.byType(PlayerPanel))
        .first;
    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');""",
     """    final bo = three.game.players.firstWhere((p) => p.name == 'Bo');""")
print('done')
