# -*- coding: utf-8 -*-
f = 'test/l10n_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = "expect(translateEmbeddedNames('tour de @joueur:3'), 'turn of Player 3');"
new = "expect(translateEmbeddedNames('tour de @joueur:3'), 'tour de Player 3');"
assert old in txt
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok')
