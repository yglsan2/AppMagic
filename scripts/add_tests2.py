# -*- coding: utf-8 -*-
f = 'test/l10n_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
tests = """
  test('translateEmbeddedNames re-traduit les noms embarqués dans un texte', () {
    ttLang = AppLang.en;
    expect(translateEmbeddedNames('Joueur 2 est à terre'), 'Player 2 est à terre');
    expect(translateEmbeddedNames('Joueur1 + Player 3 reviennent'), 'Player 1 + Player 3 reviennent');
    ttLang = AppLang.lv;
    expect(translateEmbeddedNames('Joueur 4 sāk'), 'Spēlētājs 4 sāk');
    // texte sans nom par défaut : inchangé
    expect(translateEmbeddedNames('Alice gagne 5 PV'), 'Alice gagne 5 PV');
    ttLang = AppLang.fr;
  });
"""
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + tests + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
