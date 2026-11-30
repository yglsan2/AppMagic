# -*- coding: utf-8 -*-
f = 'test/l10n_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')

# import models.dart si besoin
if "import 'package:mtg_table/domain/models.dart';" not in txt:
    lines = txt.split('\n')
    idxs = [i for i, l in enumerate(lines) if l.startswith('import ')]
    lines.insert(idxs[-1] + 1, "import 'package:mtg_table/domain/models.dart';")
    txt = '\n'.join(lines)

tests = """
  test('displayPlayerName re-traduit les noms par défaut (avec ou sans espace)', () {
    ttLang = AppLang.fr;
    expect(displayPlayerName('Joueur 2'), 'Joueur 2');
    expect(displayPlayerName('Joueur2'), 'Joueur 2');
    ttLang = AppLang.en;
    expect(displayPlayerName('Joueur 2'), 'Player 2');
    expect(displayPlayerName('Joueur2'), 'Player 2');
    expect(displayPlayerName('Player 3'), 'Player 3');
    ttLang = AppLang.lv;
    expect(displayPlayerName('Joueur 4'), 'Spēlētājs 4');
    expect(displayPlayerName('Spēlētājs4'), 'Spēlētājs 4');
    // un nom personnalisé n'est jamais touché
    expect(displayPlayerName('Alice'), 'Alice');
    ttLang = AppLang.fr;
  });
"""
marker = '\n}\n'
assert txt.rstrip().endswith('}')
# insère avant la dernière accolade fermante de main()
idx = txt.rstrip().rfind('\n}')
txt = txt[:idx] + tests + txt[idx:]
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok tests ajoutes')
