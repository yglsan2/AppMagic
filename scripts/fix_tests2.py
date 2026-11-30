# -*- coding: utf-8 -*-
f = 'test/widget_test.dart'
raw = open(f, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
txt = raw.replace('\r\n', '\n')
old = """    await tester.tap(
      find.descendant(of: anaPanel, matching: find.text('Cdt')),
    );"""
new = """    await tester.tap(
      find.descendant(of: anaPanel, matching: find.text('Cdt')).first,
    );"""
n = txt.count(old)
assert n == 2, n
txt = txt.replace(old, new)
if crlf:
    txt = txt.replace('\n', '\r\n')
open(f, 'w', encoding='utf-8', newline='').write(txt)
print('ok', n, 'taps corrigés')
